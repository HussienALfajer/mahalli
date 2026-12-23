
import 'package:drift/drift.dart';
import 'package:mahalli_sync/mahalli_sync.dart';

/// Keeps identifiers as 16 bytes in the database and as [RecordId] in code.
final class RecordIdConverter extends TypeConverter<RecordId, Uint8List> {
  const RecordIdConverter();

  @override
  RecordId fromSql(Uint8List fromDb) => RecordId.fromBytes(fromDb);

  @override
  Uint8List toSql(RecordId value) => value.bytes;
}
