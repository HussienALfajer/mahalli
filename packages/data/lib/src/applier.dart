import 'package:drift/drift.dart';
import 'package:mahalli_sync/mahalli_sync.dart';

import 'database.dart';
import 'operation_body.dart';
import 'tables.dart';

/// Writes an operation and its results. Local saves and operations from other devices go through the same code, so a
/// device cannot store its own work in another way than the rest of the shop does.
final class Applier {
  const Applier(this._db);

  final ShopDatabase _db;

  /// Takes in an operation from elsewhere. One that is already here counts once.
  Future<void> applyOnce(Operation operation) async {
    final known =
        await (_db.select(_db.operations)
              ..where((o) => o.device.equalsValue(operation.device) & o.number.equals(operation.number)))
            .getSingleOrNull();
    if (known == null) return apply(operation);
    if (known.fingerprint != operation.fingerprint) {
      throw CannotApply('operation ${operation.number} of ${operation.device} is here with other content');
    }
  }

  /// Call inside a transaction: the operation is stored whole or not at all.
  Future<void> apply(Operation operation) async {
    if (operation.format > bodyFormat) {
      throw CannotApply('format ${operation.format} is newer than $bodyFormat', isNewer: true);
    }
    final body = OperationBody.decode(operation.body);
    await _db
        .into(_db.operations)
        .insert(
          OperationsCompanion.insert(
            device: operation.device,
            number: operation.number,
            format: operation.format,
            made: operation.made.value,
            madeAt: operation.madeAt.microsecondsSinceEpoch,
            body: operation.body,
            fingerprint: operation.fingerprint,
          ),
        );
    for (final row in body.rows) {
      await _insert(row, operation);
    }
    for (final change in body.changes) {
      if (!(changeableFields[change.table]?.contains(change.field) ?? false)) {
        throw CannotApply('${change.table}.${change.field} never changes');
      }
      await _db
          .into(_db.fieldChanges)
          .insert(
            FieldChangesCompanion.insert(
              id: change.id,
              device: operation.device,
              number: operation.number,
              targetTable: change.table,
              record: change.record,
              field: change.field,
              value: Value(change.value?.toString()),
              replaces: Value(change.replaces),
            ),
          );
      await settle(change.table, change.record, change.field);
    }
  }

  /// Notes when the server received an operation. A clock that ran ahead loses its lead here, so the fields the
  /// operation changed are settled again.
  Future<void> receive(RecordId device, int number, Stamp received, {bool afterRemoval = false}) async {
    await _db
        .into(_db.receipts)
        .insert(
          ReceiptsCompanion.insert(device: device, number: number, received: received.value, afterRemoval: Value(afterRemoval ? 1 : 0)),
          mode: InsertMode.insertOrIgnore,
        );
    final changes = await (_db.select(_db.fieldChanges)..where((c) => c.device.equalsValue(device) & c.number.equals(number))).get();
    for (final change in changes) {
      await settle(change.targetTable, change.record, change.field);
    }
  }

  /// Gives a field the value of the latest change, by the moment each one counts as made.
  Future<void> settle(String table, RecordId record, String field) async {
    final latest = await _db.changesOfField(table: table, record: record, field: field).get();
    final value = latest.first.value;
    final kind = syncedTables[table]![field]!;
    await _db.customUpdate(
      'UPDATE $table SET $field = ? WHERE id = ?',
      variables: [
        switch (kind) {
          ColumnKind.number => Variable<int>(value == null ? null : int.parse(value)),
          _ => Variable<String>(value),
        },
        Variable<Uint8List>(record.bytes),
      ],
      updates: {_table(table)},
    );
  }

  Future<void> _insert(NewRow row, Operation operation) async {
    final values = <String, Object?>{
      ...row.values,
      if (tablesWithOrigin.contains(row.table)) ...{
        'device': operation.device,
        'operation': operation.number,
        'made': operation.made.value,
        'made_at': operation.madeAt.microsecondsSinceEpoch,
      },
    };
    try {
      await _db.customInsert(
        'INSERT INTO ${row.table} (${values.keys.map((column) => '"$column"').join(', ')}) '
        'VALUES (${List.filled(values.length, '?').join(', ')})',
        variables: [
          for (final value in values.values)
            switch (value) {
              final RecordId id => Variable<Uint8List>(id.bytes),
              final int number => Variable<int>(number),
              final String text => Variable<String>(text),
              _ => const Variable<String>(null),
            },
        ],
        updates: {_table(row.table)},
      );
    } on Exception catch (error) {
      throw CannotApply('${row.table}: $error');
    }
  }

  TableInfo<Table, Object?> _table(String name) => _db.allTables.firstWhere((table) => table.actualTableName == name);
}
