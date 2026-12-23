import 'dart:convert';

import 'package:mahalli_sync/mahalli_sync.dart';

import 'tables.dart';

/// An operation that this version cannot take in. It is never skipped: skipping is how devices drift apart.
final class CannotApply implements Exception {
  const CannotApply(this.reason, {this.isNewer = false});
  final String reason;

  /// It comes from a newer version of the application, so an update solves it.
  final bool isNewer;

  @override
  String toString() => 'CannotApply: $reason';
}

/// A new row of a synced table. Values are an identifier, a text, a whole number or null.
final class NewRow {
  const NewRow(this.table, this.values);
  final String table;
  final Map<String, Object?> values;
}

/// A new value for one field, naming the change it replaces: null when it replaces the value the record was made with.
///
/// That is how two changes made without seeing each other are told apart from one that follows another.
final class FieldChange {
  const FieldChange({required this.id, required this.table, required this.record, required this.field, required this.value, this.replaces});
  final RecordId id;
  final String table;
  final RecordId record;
  final String field;
  final Object? value;
  final RecordId? replaces;
}

/// The inside of an operation: the results of one save, never instructions to calculate them again (decision 0009).
final class OperationBody {
  const OperationBody({required this.kind, this.by, this.rows = const [], this.changes = const []});

  factory OperationBody.decode(String text) {
    try {
      final json = jsonDecode(text) as Map<String, Object?>;
      return OperationBody(
        kind: json['kind']! as String,
        by: _id(json['by']),
        rows: [
          for (final item in json['rows']! as List<Object?>)
            if (item case [final String table, final Map<String, Object?> values])
              NewRow(table, {for (final MapEntry(:key, :value) in values.entries) key: _read(table, key, value)})
            else
              throw const CannotApply('a row of unknown form'),
        ],
        changes: [
          for (final item in json['changes']! as List<Object?>)
            if (item case [
              final String id,
              final String table,
              final String record,
              final String field,
              final Object? value,
              final String? replaces,
            ])
              FieldChange(
                id: RecordId.parse(id),
                table: table,
                record: RecordId.parse(record),
                field: field,
                value: _read(table, field, value),
                replaces: _id(replaces),
              )
            else
              throw const CannotApply('a change of unknown form'),
        ],
      );
    } on CannotApply {
      rethrow;
    } on Object catch (error) {
      throw CannotApply('$error');
    }
  }

  /// What happened, for people who read the log: `trial_entry.issued`.
  final String kind;
  final RecordId? by;
  final List<NewRow> rows;
  final List<FieldChange> changes;

  String encode() => jsonEncode({
    'kind': kind,
    'by': by?.toString(),
    'rows': [
      for (final row in rows)
        [
          row.table,
          {for (final MapEntry(:key, :value) in row.values.entries) key: _write(row.table, key, value)},
        ],
    ],
    'changes': [
      for (final change in changes)
        [
          '${change.id}',
          change.table,
          '${change.record}',
          change.field,
          _write(change.table, change.field, change.value),
          change.replaces?.toString(),
        ],
    ],
  });

  static RecordId? _id(Object? value) => value == null ? null : RecordId.parse(value as String);

  static ColumnKind _kindOf(String table, String column) =>
      syncedTables[table]?[column] ?? (throw CannotApply('$table.$column is not known here'));

  static String? _write(String table, String column, Object? value) => switch ((_kindOf(table, column), value)) {
    (_, null) => null,
    (ColumnKind.id, final RecordId id) => '$id',
    (ColumnKind.text, final String text) => text,
    (ColumnKind.number, final int number) => '$number',
    (final kind, _) => throw ArgumentError.value(value, '$table.$column', 'Not a ${kind.name}'),
  };

  static Object? _read(String table, String column, Object? value) {
    final kind = _kindOf(table, column);
    if (value == null) return null;
    if (value is! String) throw CannotApply('$table.$column is not a text');
    return switch (kind) {
      ColumnKind.id => RecordId.parse(value),
      ColumnKind.text => value,
      ColumnKind.number => int.parse(value),
    };
  }
}
