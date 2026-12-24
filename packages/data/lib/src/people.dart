import 'dart:math';

import 'package:drift/drift.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_sync/mahalli_sync.dart';

import 'database.dart';
import 'operation_body.dart';
import 'pin_check.dart';
import 'recorder.dart';
import 'tables.dart';

/// Somebody who works in the shop, or did.
final class Employee {
  const Employee({
    required this.id,
    required this.branch,
    required this.name,
    required this.role,
    required this.permissions,
    this.isStopped = false,
    this.isSuspended = false,
    this.pinIsTemporary = false,
  });

  factory Employee.of(EmployeeRow row) {
    final role = row.isOwner == 1 ? Role.owner : Role.of(row.role);
    return Employee(
      id: row.id,
      branch: row.branch,
      name: row.name,
      role: role,
      permissions: {
        for (final permission in Permission.values)
          if (role == Role.owner || _holds(row, permission)) permission,
      },
      isStopped: row.pinStopped == 1,
      isSuspended: row.isSuspended == 1,
      pinIsTemporary: row.pinIsTemporary == 1,
    );
  }

  final RecordId id;
  final RecordId branch;
  final String name;
  final Role role;
  final Set<Permission> permissions;

  /// The PIN stopped after too many wrong attempts.
  final bool isStopped;

  /// No longer works here. Never deleted, so that what they recorded keeps their name.
  final bool isSuspended;

  /// Somebody else made the PIN, so its first use asks for their own.
  final bool pinIsTemporary;

  bool get isOwner => role == Role.owner;
  PinOwner get pinOwner => isOwner ? PinOwner.owner : PinOwner.staff;
  bool may(Permission permission) => permissions.contains(permission);

  /// How far they may go with the others.
  StaffManager get asManager => StaffManager(role, permissions);
  bool get managesStaff => asManager.managesStaff;

  static bool _holds(EmployeeRow row, Permission permission) =>
      switch (permission) {
        Permission.seeCost => row.seeCost,
        Permission.sellBelowPrice => row.sellBelowPrice,
        Permission.discountAboveLimit => row.discountAboveLimit,
        Permission.changeInvoice => row.changeInvoice,
        Permission.refund => row.refund,
        Permission.adjustQuantity => row.adjustQuantity,
        Permission.useCashBox => row.useCashBox,
        Permission.seeOthersSales => row.seeOthersSales,
        Permission.seeDebts => row.seeDebts,
        Permission.changeExchangeRate => row.changeExchangeRate,
        Permission.seePasscodes => row.seePasscodes,
        Permission.exportData => row.exportData,
      } ==
      1;
}

/// The one who asked may not do this. Nothing was saved.
final class NotAllowed implements Exception {
  const NotAllowed(this.what);
  final String what;

  @override
  String toString() => 'NotAllowed: $what';
}

/// The name cannot be given. Nothing was saved.
final class NameRefused implements Exception {
  const NameRefused(this.problem);
  final NameProblem problem;

  @override
  String toString() => 'NameRefused: ${problem.name}';
}

/// The new PIN is the temporary one that somebody else knows. Nothing was saved.
final class StillTemporary implements Exception {
  const StillTemporary();
}

/// Two people changed the same thing about one employee without seeing each other, and not to the same value.
final class StaffDifference {
  const StaffDifference({
    required this.id,
    required this.employee,
    required this.what,
    required this.earlier,
    required this.earlierBy,
    required this.later,
    required this.laterBy,
    required this.counting,
  });

  /// The change that lost. The owner settles it by looking.
  final RecordId id;

  final RecordId employee;
  final StaffField what;

  /// As stored: the key of a role, or `1` and `0`.
  final String earlier;
  final RecordId earlierBy;

  final String later;
  final RecordId laterBy;

  /// What counts now: [later], unless somebody has changed it again since.
  final String counting;
}

/// What two people can differ about.
sealed class StaffField {
  const StaffField();

  factory StaffField.of(String column) => switch (column) {
    'role' => const RoleField(),
    'is_suspended' => const SuspensionField(),
    _ => PermissionField(Permission.values.firstWhere((permission) => permission.key == column)),
  };
}

final class RoleField extends StaffField {
  const RoleField();
}

final class SuspensionField extends StaffField {
  const SuspensionField();
}

final class PermissionField extends StaffField {
  const PermissionField(this.permission);
  final Permission permission;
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

/// A staff PIN that stopped working until somebody gives a temporary one.
final class PinStopped extends SignInResult {
  const PinStopped();
}

/// They no longer work here.
final class Suspended extends SignInResult {
  const Suspended();
}

/// Leaves a save without writing anything.
final class _NothingToSave implements Exception {
  const _NothingToSave();
}

final class _StaffChange {
  _StaffChange.of(StaffChangesResult row)
    : id = row.id,
      record = row.record,
      field = row.field,
      value = row.value!,
      replaces = row.replaces,
      by = RecordId.parse(row.madeBy),
      isSettled = row.isSettled;

  final RecordId id;
  final RecordId record;
  final String field;
  final String value;
  final RecordId? replaces;
  final RecordId by;
  final bool isSettled;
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

  /// Tries a PIN at the sign-in.
  Future<SignInResult> signIn(RecordId employee, String pin) => _try(employee, pin);

  /// Tries a PIN. The attempt is counted before the PIN is looked at, so closing the application does not undo it.
  Future<SignInResult> _try(RecordId employee, String pin) async {
    final row = await _row(employee);
    if (row.isSuspended == 1) return const Suspended();
    if (row.pinStopped == 1) return const PinStopped();
    if (await _attempts(row) case SignInAttemptsRow(:final failures) when isStopped(failures, Employee.of(row).pinOwner)) {
      // The application was closed before it could write the stop down.
      await _noteStop(row, failures);
      return const PinStopped();
    }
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
      // Checking takes a moment, and what somebody changed meanwhile counts.
      final now = await _row(employee);
      return now.isSuspended == 1 ? const Suspended() : SignedIn(Employee.of(now));
    }
    if (wait > Duration.zero) await _noteStop(row, failures);
    return isStopped(failures, Employee.of(row).pinOwner) ? const PinStopped() : WrongPin(failures: failures, wait: wait);
  }

  /// How long a name still has to wait. Zero when it may try.
  Future<Duration> waitLeft(RecordId employee) async => _waitLeft(await _attempts(await _row(employee)));

  /// Adds somebody and returns their temporary PIN, which is kept nowhere. [switches] are the permissions that differ
  /// from what the role starts with.
  Future<String> add({required Employee by, required String name, required Role role, Map<Permission, bool> switches = const {}}) async {
    final id = _recorder.ids.next();
    final (pin, check) = await _temporaryPin();
    final bare = name.trim();
    await _recorder.save(() async {
      final manager = await present(by);
      if (!manager.manages(role)) throw NotAllowed('adding ${role.key}');
      _requireSwitches(manager, switches);
      await _requireName(bare, except: null);
      final permissions = _switched(manager.startOf(role), switches);
      final usual = usualPermissions(role);
      NewRow audit(String event, {String? before, String? after}) =>
          _recorder.audit(branch: by.branch, event: event, employee: by.id, record: id, oldValue: before, newValue: after);
      return OperationBody(
        kind: 'employee.added',
        by: by.id,
        rows: [
          newEmployee(id: id, branch: by.branch, name: bare, role: role, permissions: permissions, pinCheck: check, pinIsTemporary: true),
          audit('employee.added', after: bare),
          audit('employee.role', after: role.key),
          for (final permission in Permission.values)
            if (permissions.contains(permission) != usual.contains(permission))
              audit(
                'employee.permission.${permission.key}',
                before: _onOff(usual.contains(permission)),
                after: _onOff(permissions.contains(permission)),
              ),
        ],
      );
    });
    return pin;
  }

  /// Changes the name, the role and single permissions in one save. A new role sets all twelve permissions again, and
  /// [switches] then differ from what it starts with. Only what somebody touched belongs in the call, so that it does
  /// not undo what another device changed meanwhile.
  Future<void> change({
    required Employee by,
    required RecordId employee,
    String? name,
    Role? role,
    Map<Permission, bool> switches = const {},
  }) async {
    final bare = name?.trim();
    final kind = role != null ? 'employee.role' : 'employee.changed';
    try {
      await _recorder.save(() async {
        final manager = await present(by);
        final row = await _row(employee);
        final before = Employee.of(row);
        final isOwnName = manager.role == Role.owner && by.id == employee && role == null && switches.isEmpty;
        if (before.isSuspended || !(manager.manages(before.role) || isOwnName)) throw NotAllowed('changing ${before.role.key}');
        if (role != null && !manager.manages(role)) throw NotAllowed('giving ${role.key}');
        _requireSwitches(manager, switches);
        final isRenamed = bare != null && bare != before.name;
        if (isRenamed) await _requireName(bare, except: employee);
        final isNewRole = role != null && role != before.role;
        final after = _switched(isNewRole ? manager.startOf(role) : before.permissions, switches);
        final (changes, settled) = await _staffChanges(by: by, manager: manager, row: row, {
          if (isNewRole) 'role': role.key,
          for (final permission in Permission.values)
            if (isNewRole || after.contains(permission) != before.may(permission)) permission.key: after.contains(permission) ? 1 : 0,
        });
        if (!isRenamed && changes.isEmpty) {
          throw const _NothingToSave();
        }
        NewRow audit(String event, String was, String becomes) =>
            _recorder.audit(branch: row.branch, event: event, employee: by.id, record: employee, oldValue: was, newValue: becomes);
        return OperationBody(
          kind: kind,
          by: by.id,
          rows: [
            if (isRenamed) audit('employee.renamed', before.name, bare),
            if (isNewRole) audit('employee.role', before.role.key, role.key),
            for (final permission in Permission.values)
              if (after.contains(permission) != before.may(permission))
                audit('employee.permission.${permission.key}', _onOff(before.may(permission)), _onOff(after.contains(permission))),
            ...settled,
          ],
          changes: [if (isRenamed) await _recorder.change('employees', employee, 'name', bare), ...changes],
        );
      });
    } on _NothingToSave {
      // Everything is as they want it already.
    }
  }

  /// Ends somebody's access. Everything they recorded keeps their name.
  Future<void> suspend({required Employee by, required RecordId employee}) => _recorder.save(() async {
    final (manager, row) = await _managed(by, employee, isSuspended: false);
    final (changes, settled) = await _staffChanges(by: by, manager: manager, row: row, {'is_suspended': 1});
    return OperationBody(
      kind: 'employee.suspended',
      by: by.id,
      rows: [_state(row, by, 'employee.suspended', 'working', 'suspended'), ...settled],
      changes: changes,
    );
  });

  /// Lets a suspended employee work again, with a new temporary PIN, which is returned.
  Future<String> bringBack({required Employee by, required RecordId employee}) async {
    final (pin, check) = await _temporaryPin();
    await _recorder.save(() async {
      final (manager, row) = await _managed(by, employee, isSuspended: true);
      final (changes, settled) = await _staffChanges(by: by, manager: manager, row: row, {'is_suspended': 0});
      return OperationBody(
        kind: 'employee.brought_back',
        by: by.id,
        rows: [
          _state(row, by, 'employee.brought_back', 'suspended', 'working'),
          _state(row, by, 'employee.pin_given', _pinState(row), 'temporary'),
          ...settled,
        ],
        changes: [...changes, ...await _newPin(row.id, check, isTemporary: true)],
      );
    });
    return pin;
  }

  /// Replaces somebody's PIN by a temporary one, which is returned, and ends a stop. Whoever is signed in stays so.
  Future<String> giveTemporaryPin({required Employee by, required RecordId employee}) async {
    final (pin, check) = await _temporaryPin();
    await _recorder.save(() async {
      final (_, row) = await _managed(by, employee, isSuspended: false);
      return OperationBody(
        kind: 'employee.pin_given',
        by: by.id,
        rows: [_state(row, by, 'employee.pin_given', _pinState(row), 'temporary')],
        changes: await _newPin(row.id, check, isTemporary: true),
      );
    });
    return pin;
  }

  /// Whether [pin] is the one that works now. Not an attempt to sign in: only for somebody who has just done that.
  Future<bool> isPresentPin(RecordId employee, String pin) async => _pinCheck.matches(pin, (await _row(employee)).pinCheck);

  /// The own PIN of somebody who signed in with a temporary one. It must be another.
  Future<void> chooseOwnPin({required Employee by, required String pin}) async {
    _requireGood(pin, by.pinOwner);
    if (await isPresentPin(by.id, pin)) throw ArgumentError('PIN refused: it is the temporary one');
    await _setOwnPin(by, pin);
  }

  /// A new own PIN, after the present one was typed. A wrong one counts like a wrong one at the sign-in. Anything but
  /// [SignedIn] means that nothing changed. A temporary PIN has to be replaced by another: whoever gave it knows it.
  Future<SignInResult> changeOwnPin({required Employee by, required String present, required String pin}) async {
    _requireGood(pin, by.pinOwner);
    final result = await _try(by.id, present);
    if (result case SignedIn(:final employee)) {
      if (employee.pinIsTemporary && await isPresentPin(by.id, pin)) throw const StillTemporary();
      await _setOwnPin(by, pin);
    }
    return result;
  }

  Future<void> _setOwnPin(Employee by, String pin) async {
    final check = await _pinCheck.make(pin);
    await _recorder.save(() async {
      final row = await _row(by.id);
      if (row.isSuspended == 1 || row.pinStopped == 1) throw const NotAllowed('a new PIN');
      return OperationBody(
        kind: 'employee.pin_chosen',
        by: by.id,
        rows: [_state(row, by, 'employee.pin_chosen', _pinState(row), 'own')],
        changes: await _newPin(row.id, check, isTemporary: false),
      );
    });
  }

  /// What two people changed without seeing each other and the owner has not looked at yet.
  Stream<List<StaffDifference>> watchDifferences() => _db.staffChanges(fields: staffFields.toList()).watch().map(_differences);

  /// The owner has looked at these differences of one employee. They are gone on every device after sync.
  Future<void> lookedAt({required Employee by, required RecordId employee, required Iterable<StaffDifference> seen}) =>
      _recorder.save(() async {
        if ((await present(by)).role != Role.owner) throw const NotAllowed('looking at differences');
        final row = await _row(employee);
        final changes = await _changesOf(employee);
        return OperationBody(
          kind: 'employee.differences_seen',
          by: by.id,
          rows: [
            for (final change in changes)
              if (!change.isSettled && seen.any((difference) => difference.id == change.id)) _settled(row.branch, by, change.id),
          ],
        );
      });

  /// What [somebody] may do at this moment, by the database and not by what their screen was drawn with.
  Future<StaffManager> present(Employee somebody) async {
    final now = Employee.of(await _row(somebody.id));
    return now.isSuspended ? const StaffManager(Role.seller, {}) : now.asManager;
  }

  static NewRow newEmployee({
    required RecordId id,
    required RecordId branch,
    required String name,
    required Role role,
    required Set<Permission> permissions,
    required String pinCheck,
    required bool pinIsTemporary,
  }) => NewRow('employees', {
    'id': id,
    'branch': branch,
    'name': name,
    'is_owner': role == Role.owner ? 1 : 0,
    'role': role.key,
    'is_suspended': 0,
    for (final permission in Permission.values) permission.key: permissions.contains(permission) ? 1 : 0,
    'pin_check': pinCheck,
    'pin_is_temporary': pinIsTemporary ? 1 : 0,
    'pin_stopped': 0,
  });

  static final _random = Random.secure();

  Future<(String, String)> _temporaryPin() async {
    final pin = makeTemporaryPin(_random);
    return (pin, await _pinCheck.make(pin));
  }

  /// The check value and whether it is temporary always change in one operation. A temporary one also ends a stop, seen
  /// here or not.
  Future<List<FieldChange>> _newPin(RecordId employee, String check, {required bool isTemporary}) async => [
    await _recorder.change('employees', employee, 'pin_check', check),
    await _recorder.change('employees', employee, 'pin_is_temporary', isTemporary ? 1 : 0),
    if (isTemporary) await _recorder.change('employees', employee, 'pin_stopped', 0),
  ];

  static String _pinState(EmployeeRow row) => row.pinIsTemporary == 1 ? 'temporary' : 'own';
  static String _onOff(bool on) => on ? 'on' : 'off';

  static Set<Permission> _switched(Set<Permission> start, Map<Permission, bool> switches) => {
    for (final permission in Permission.values)
      if (switches[permission] ?? start.contains(permission)) permission,
  };

  NewRow _state(EmployeeRow row, Employee by, String event, String before, String after) =>
      _recorder.audit(branch: row.branch, event: event, employee: by.id, record: row.id, oldValue: before, newValue: after);

  NewRow _settled(RecordId branch, Employee by, RecordId change) =>
      NewRow('settled_changes', {'id': _recorder.ids.next(), 'branch': branch, 'employee': by.id, 'field_change': change});

  Future<(StaffManager, EmployeeRow)> _managed(Employee by, RecordId employee, {required bool isSuspended}) async {
    final manager = await present(by);
    final row = await _row(employee);
    final other = Employee.of(row);
    if (!manager.manages(other.role) || other.isSuspended != isSuspended) throw NotAllowed('managing ${other.role.key}');
    return (manager, row);
  }

  void _requireSwitches(StaffManager manager, Map<Permission, bool> switches) {
    for (final permission in switches.keys) {
      if (!manager.maySwitch(permission)) throw NotAllowed('switching ${permission.key}');
    }
  }

  Future<void> _requireName(String name, {required RecordId? except}) async {
    final rows = await (_db.select(_db.employees)..where((e) => e.isSuspended.equals(0))).get();
    final others = [
      for (final row in rows)
        if (row.id != except) row.name,
    ];
    if (checkEmployeeName(name, others: others) case final NameProblem problem) throw NameRefused(problem);
  }

  /// The changes, and the older ones they settle: a change follows only one other, so without this a value that two
  /// people had both chosen would come back as a difference. What the owner has yet to see stays, unless it is the owner
  /// who changes it now.
  Future<(List<FieldChange>, List<NewRow>)> _staffChanges(
    Map<String, Object> values, {
    required Employee by,
    required StaffManager manager,
    required EmployeeRow row,
  }) async {
    final changes = [
      for (final change in await _changesOf(row.id))
        if (values.containsKey(change.field)) change,
    ];
    final open = _open(changes).where((change) => !change.isSettled).toList();
    final differences = _differing(changes).map((found) => found.loser.id).toSet();
    final counting = {for (final field in values.keys) _open(changes).where((change) => change.field == field).firstOrNull?.id};
    return (
      [for (final MapEntry(key: field, :value) in values.entries) await _recorder.change('employees', row.id, field, value)],
      [
        for (final change in open)
          if (!counting.contains(change.id) && (manager.role == Role.owner || !differences.contains(change.id)))
            _settled(row.branch, by, change.id),
      ],
    );
  }

  Future<List<_StaffChange>> _changesOf(RecordId employee) async => [
    for (final change in (await _db.staffChanges(fields: staffFields.toList()).get()).map(_StaffChange.of))
      if (change.record == employee) change,
  ];

  /// Those that no other change replaces, the one that counts first.
  static List<_StaffChange> _open(List<_StaffChange> changes) {
    final replaced = {for (final change in changes) change.replaces};
    return [
      for (final change in changes)
        if (!replaced.contains(change.id)) change,
    ];
  }

  static List<StaffDifference> _differences(List<StaffChangesResult> rows) {
    final changes = [for (final row in rows) _StaffChange.of(row)];
    return [
      for (final (:loser, :against, :winner) in _differing(changes))
        if (changes.indexOf(against) < changes.indexOf(loser))
          _difference(earlier: loser, later: against, loser: loser, winner: winner)
        else
          _difference(earlier: against, later: loser, loser: loser, winner: winner),
    ];
  }

  static StaffDifference _difference({
    required _StaffChange earlier,
    required _StaffChange later,
    required _StaffChange loser,
    required _StaffChange winner,
  }) => StaffDifference(
    id: loser.id,
    employee: loser.record,
    what: StaffField.of(loser.field),
    earlier: earlier.value,
    earlierBy: earlier.by,
    later: later.value,
    laterBy: later.by,
    counting: winner.value,
  );

  /// Each open change that lost, with another person's other value that it did not see, and the change that counts.
  ///
  /// The other value may have been changed again since, even to the value that lost: the owner is told all the same,
  /// because otherwise whoever won could take the notice away from them.
  static Iterable<({_StaffChange loser, _StaffChange against, _StaffChange winner})> _differing(List<_StaffChange> changes) sync* {
    final byId = {for (final change in changes) change.id: change};
    Iterable<_StaffChange> back(_StaffChange change) sync* {
      for (_StaffChange? at = change; at != null; at = byId[at.replaces]) {
        yield at;
      }
    }

    final counting = <(RecordId, String), _StaffChange>{};
    for (final change in _open(changes)) {
      final winner = counting.putIfAbsent((change.record, change.field), () => change);
      if (change.isSettled || winner == change) continue;
      final known = back(change).toSet();
      final against = back(winner)
          .where((other) => !known.contains(other) && other.value != change.value && other.by != change.by)
          .firstOrNull;
      if (against != null) yield (loser: change, against: against, winner: winner);
    }
  }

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
