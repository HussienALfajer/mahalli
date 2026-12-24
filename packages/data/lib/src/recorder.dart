import 'dart:async';

import 'package:drift/drift.dart';
import 'package:mahalli_sync/mahalli_sync.dart';

import 'applier.dart';
import 'database.dart';
import 'operation_body.dart';
import 'shop_clock.dart';
import 'tables.dart';

/// Thrown inside [Recorder.save]: everything is as it should be already, so nothing is written.
final class NothingToSave implements Exception {
  const NothingToSave();
}

/// Turns every save into one operation, in the same transaction as the rows it makes (decision 0009).
final class Recorder {
  Recorder({required ShopDatabase db, required this.device, required this.clock, required this.ids, required Stamp latest})
    : _db = db,
      _applier = Applier(db),
      _stamps = HybridClock(now: clock.now, last: latest);

  final ShopDatabase _db;
  final Applier _applier;
  final HybridClock _stamps;
  final RecordId device;
  final ShopClock clock;
  final IdMaker ids;
  final _saved = StreamController<void>.broadcast();

  /// Speaks after every save, so that sync runs right away.
  Stream<void> get saved => _saved.stream;

  /// Saves what [build] returns, all or nothing. [build] runs inside the transaction and may read what it needs, such
  /// as the last document number; [andAlso] writes rows that never leave the device.
  Future<OperationBody> save(Future<OperationBody> Function() build, {Future<void> Function()? andAlso}) async {
    final (body, madeAt) = await _db.transaction(() async {
      final body = await build();
      final madeAt = clock.now();
      await _applier.apply(
        Operation.seal(
          device: device,
          number: await highestNumber() + 1,
          format: bodyFormat,
          made: _stamps.tick(),
          madeAt: madeAt,
          body: body.encode(),
        ),
      );
      await andAlso?.call();
      return (body, madeAt);
    });
    clock.noteRecorded(madeAt);
    _saved.add(null);
    return body;
  }

  /// A change of one field, naming the change it replaces.
  Future<FieldChange> change(String table, RecordId record, String field, Object? value) async {
    final earlier = await _db.changesOfField(table: table, record: record, field: field).get();
    return FieldChange(id: ids.next(), table: table, record: record, field: field, value: value, replaces: earlier.firstOrNull?.id);
  }

  NewRow audit({
    required RecordId branch,
    required String event,
    RecordId? employee,
    RecordId? record,
    String? oldValue,
    String? newValue,
  }) => NewRow('audit_log', {
    'id': ids.next(),
    'branch': branch,
    'employee': employee,
    'event': event,
    'record': record,
    'old_value': oldValue,
    'new_value': newValue,
  });

  Future<int> highestNumber() async {
    final highest = _db.operations.number.max();
    final query = _db.selectOnly(_db.operations)
      ..addColumns([highest])
      ..where(_db.operations.device.equalsValue(device));
    return (await query.getSingle()).read(highest) ?? 0;
  }

  /// The kind of the operation in which a person corrected the clock.
  static const clockSet = 'clock.set';

  /// The latest time this device has recorded since its clock was last set right. What came before that is no measure.
  Future<DateTime?> lastRecorded() async {
    final row = await _db
        .customSelect(
          'SELECT max(made_at) AS last FROM operations WHERE device = ?1 AND number >= '
          '(SELECT coalesce(max(operation), 0) FROM audit_log WHERE device = ?1 AND event = ?2)',
          variables: [Variable<Uint8List>(device.bytes), const Variable<String>(clockSet)],
        )
        .getSingle();
    final last = row.read<int?>('last');
    return last == null ? null : DateTime.fromMicrosecondsSinceEpoch(last, isUtc: true);
  }

  /// Called by sync with effective stamps only.
  void observe(Stamp seen) => _stamps.observe(seen);

  Future<void> close() => _saved.close();
}
