import 'package:drift/drift.dart';
import 'package:drift/isolate.dart';
import 'package:drift/native.dart';
import 'package:mahalli_sync/mahalli_sync.dart';

import 'converters.dart';
import 'tables.dart';

part 'database.g.dart';

/// The shop's database on this device. The schema is in `schema.drift`.
@DriftDatabase(include: {'schema.drift'})
final class ShopDatabase extends _$ShopDatabase {
  ShopDatabase._(super.executor);

  /// Opens the file on this isolate.
  factory ShopDatabase.open(String path, DatabaseKey key) =>
      ShopDatabase._(NativeDatabase.opened(openEncryptedDatabase(path, key)));

  /// Opens the file on an isolate of its own, so that writing to a slow phone's storage never holds up a frame.
  static Future<ShopDatabase> openInBackground(String path, DatabaseKey key) async {
    final keyHex = key.hex;
    final isolate = await DriftIsolate.spawn(
      () => NativeDatabase.opened(openEncryptedDatabase(path, DatabaseKey.parse(keyHex))),
    );
    return ShopDatabase._(await isolate.connect(singleClientMode: true));
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      for (final table in insertOnlyTables) {
        for (final change in ['UPDATE', 'DELETE']) {
          await customStatement(
            'CREATE TRIGGER ${table}_no_${change.toLowerCase()} BEFORE $change ON $table '
            "BEGIN SELECT raise(ABORT, '$table is insert-only'); END",
          );
        }
      }
    },
    // Forward only, numbered, and never edited after a release. An encrypted copy of the file is taken before a step runs.
    onUpgrade: (migrator, from, to) => throw StateError('No migration from schema version $from to $to'),
  );
}
