import 'package:drift/drift.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_sync/mahalli_sync.dart';

import 'database.dart';
import 'operation_body.dart';
import 'pin_check.dart';
import 'recorder.dart';

/// Somebody who works in the shop.
final class Employee {
  const Employee({required this.id, required this.branch, required this.name, required this.pinOwner, required this.isStopped});

  factory Employee.of(EmployeeRow row) => Employee(
    id: row.id,
    branch: row.branch,
    name: row.name,
    pinOwner: row.isOwner == 1 ? PinOwner.owner : PinOwner.staff,
    isStopped: row.pinStopped == 1,
  );

  final RecordId id;
  final RecordId branch;
  final String name;
  final PinOwner pinOwner;
  final bool isStopped;

  bool get isOwner => pinOwner == PinOwner.owner;
}

sealed class SignInResult {
  const SignInResult();
}

final class SignedIn extends SignInResult {
  const SignedIn(this.employee);
  final Employee employee;
}

/// The PIN was wrong. [wait] is how long the name now has to wait, zero before the fifth time in a row.
final class WrongPin extends SignInResult {
  const WrongPin({required this.failures, required this.wait});
  final int failures;
  final Duration wait;
}

/// Too many wrong attempts: nothing was tried, because the name still has to wait.
final class MustWait extends SignInResult {
  const MustWait(this.left);
  final Duration left;
}

/// A staff PIN that stopped working until somebody sets a new one.
final class PinStopped extends SignInResult {
  const PinStopped();
}

/// Who works here, and signing in. Everything happens on the device and needs no connection (decision 0011).
final class People {
  People({required this._db, required this._recorder, required this._pinCheck});

  final ShopDatabase _db;
  final Recorder _recorder;
  final PinCheck _pinCheck;

  Stream<List<Employee>> watch() =>
      (_db.select(_db.employees)..orderBy([(e) => OrderingTerm.desc(e.isOwner), (e) => OrderingTerm.asc(e.name)])).watch().map(
        (rows) => [for (final row in rows) Employee.of(row)],
      );

  /// Tries a PIN. The attempt is counted before the PIN is looked at, so closing the application does not undo it.
  Future<SignInResult> signIn(RecordId employee, String pin) async {
    final row = await _row(employee);
    if (row.pinStopped == 1) return const PinStopped();
    final (left, failures) = await _db.transaction(() async {
      final attempts = await _attempts(row);
      final failures = (attempts?.failures ?? 0) + 1;
      final left = _waitLeft(attempts);
      if (left > Duration.zero) return (left, failures);
      final wait = waitAfter(failures);
      await _db
          .into(_db.signInAttempts)
          .insertOnConflictUpdate(
            SignInAttemptsRow(
              employee: employee,
              pinCheck: row.pinCheck,
              failures: failures,
              waitUntil: wait > Duration.zero ? _recorder.clock.now().add(wait).millisecondsSinceEpoch : null,
            ),
          );
      return (Duration.zero, failures);
    });
    if (left > Duration.zero) return MustWait(left);
    final wait = waitAfter(failures);

    if (await _pinCheck.matches(westernDigits(pin), row.pinCheck)) {
      await (_db.delete(_db.signInAttempts)..where((a) => a.employee.equalsValue(employee))).go();
      return SignedIn(Employee.of(row));
    }
    if (wait > Duration.zero) await _noteStop(row, failures);
    return isStopped(failures, Employee.of(row).pinOwner) ? const PinStopped() : WrongPin(failures: failures, wait: wait);
  }

  /// How long a name still has to wait. Zero when it may try.
  Future<Duration> waitLeft(RecordId employee) async => _waitLeft(await _attempts(await _row(employee)));

  /// Adds somebody. The check of who may do that belongs to the permissions of F-EMP-002.
  Future<RecordId> add({required Employee by, required String name, required PinOwner pinOwner, required String pin}) async {
    _requireGood(pin, pinOwner);
    final id = _recorder.ids.next();
    final branch = by.branch;
    final check = await _pinCheck.make(pin);
    await _recorder.save(
      () async => OperationBody(
        kind: 'employee.added',
        by: by.id,
        rows: [
          newEmployee(id: id, branch: branch, name: name, pinOwner: pinOwner, pinCheck: check),
          _recorder.audit(branch: branch, event: 'employee.added', employee: by.id, record: id, newValue: name),
        ],
      ),
    );
    return id;
  }

  /// Sets a new PIN, which also ends a stop. The audit log says that it happened and never holds the PIN.
  Future<void> setPin({required Employee by, required RecordId employee, required String pin}) async {
    final row = await _row(employee);
    _requireGood(pin, Employee.of(row).pinOwner);
    final check = await _pinCheck.make(pin);
    await _recorder.save(
      () async => OperationBody(
        kind: 'employee.pin_set',
        by: by.id,
        rows: [_recorder.audit(branch: row.branch, event: 'employee.pin_set', employee: by.id, record: employee)],
        changes: [
          await _recorder.change('employees', employee, 'pin_check', check),
          if (row.pinStopped == 1) await _recorder.change('employees', employee, 'pin_stopped', 0),
        ],
      ),
    );
  }

  Future<void> rename({required Employee by, required RecordId employee, required String name}) async {
    final row = await _row(employee);
    await _recorder.save(
      () async => OperationBody(
        kind: 'employee.renamed',
        by: by.id,
        rows: [
          _recorder.audit(
            branch: row.branch,
            event: 'employee.renamed',
            employee: by.id,
            record: employee,
            oldValue: row.name,
            newValue: name,
          ),
        ],
        changes: [await _recorder.change('employees', employee, 'name', name)],
      ),
    );
  }

  static NewRow newEmployee({
    required RecordId id,
    required RecordId branch,
    required String name,
    required PinOwner pinOwner,
    required String pinCheck,
  }) => NewRow('employees', {
    'id': id,
    'branch': branch,
    'name': name,
    'is_owner': pinOwner == PinOwner.owner ? 1 : 0,
    'pin_check': pinCheck,
    'pin_stopped': 0,
  });

  Future<void> _noteStop(EmployeeRow row, int failures) => _recorder.save(() async {
    final stops = isStopped(failures, Employee.of(row).pinOwner);
    final event = stops ? 'sign_in.stopped' : 'sign_in.must_wait';
    return OperationBody(
      kind: event,
      rows: [_recorder.audit(branch: row.branch, event: event, record: row.id, newValue: '$failures')],
      changes: [if (stops) await _recorder.change('employees', row.id, 'pin_stopped', 1)],
    );
  });

  void _requireGood(String pin, PinOwner owner) {
    if (checkNewPin(pin, owner) case final PinProblem problem) throw ArgumentError('PIN refused: ${problem.name}');
  }

  Duration _waitLeft(SignInAttemptsRow? attempts) {
    final until = attempts?.waitUntil;
    if (until == null) return Duration.zero;
    final left = Duration(milliseconds: until - _recorder.clock.now().millisecondsSinceEpoch);
    if (left.isNegative) return Duration.zero;
    // A clock that was set back must not make the wait longer than the rule says.
    final longest = waitAfter(attempts!.failures);
    return left > longest ? longest : left;
  }

  Future<SignInAttemptsRow?> _attempts(EmployeeRow row) =>
      (_db.select(_db.signInAttempts)..where((a) => a.employee.equalsValue(row.id) & a.pinCheck.equals(row.pinCheck))).getSingleOrNull();

  Future<EmployeeRow> _row(RecordId id) => (_db.select(_db.employees)..where((e) => e.id.equalsValue(id))).getSingle();
}
