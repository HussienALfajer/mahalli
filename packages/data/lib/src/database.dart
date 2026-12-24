import 'dart:io';
import 'dart:isolate';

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
  factory ShopDatabase.open(String path, DatabaseKey key) => ShopDatabase._(NativeDatabase.opened(openEncryptedDatabase(path, key)));

  /// Opens the file on an isolate of its own, so that writing to a slow phone's storage never holds up a frame.
  static Future<ShopDatabase> openInBackground(String path, DatabaseKey key) async {
    final keyHex = key.hex;
    final isolate = await DriftIsolate.spawn(() => NativeDatabase.opened(openEncryptedDatabase(path, DatabaseKey.parse(keyHex))));
    return ShopDatabase._(await isolate.connect(singleClientMode: true));
  }

  static const _version = 3;

  /// What an earlier version of the application left is copied here, under the same key, before it is changed.
  static const copySuffix = '.before-update';

  /// Throws what keeps the file from opening, in its own type, which [openInBackground] would lose. A file of an earlier
  /// version is copied first (decision 0006).
  static void prepare(String path, DatabaseKey key) {
    final db = openEncryptedDatabase(path, key);
    try {
      final version = db.select('PRAGMA user_version').single.values.single! as int;
      if (version == 0 || version >= _version) return;
      // One that is there already is from an earlier update, or from one that was cut off.
      final copy = File('$path$copySuffix');
      if (copy.existsSync()) copy.deleteSync();
      db.execute('VACUUM INTO ?', [copy.path]);
    } finally {
      db.close();
    }
  }

  /// The same on an isolate of its own: a busy file is waited for, and the screen must not stand still meanwhile.
  static Future<void> prepareInBackground(String path, DatabaseKey key) => Isolate.run(() => prepare(path, key));

  @override
  int get schemaVersion => _version;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      for (final table in insertOnlyTables) {
        await _guard(table);
      }
    },
    // Forward only, numbered, and never edited after a release. An encrypted copy of the file is taken before a step runs.
    // Each step is one transaction together with its number, so that a power cut leaves a whole version.
    onUpgrade: (migrator, from, to) async {
      if (from < 1 || from > to) throw StateError('No migration from schema version $from to $to');
      for (var step = from + 1; step <= to; step += 1) {
        await transaction(() async {
          switch (step) {
            case 2:
              await _toVersion2(migrator);
            case 3:
              await _toVersion3(migrator);
          }
          await customStatement('PRAGMA user_version = $step');
        });
      }
    },
  );

  /// Staff, permissions and feature switches (S-001). Rows that are there get the defaults of the schema.
  Future<void> _toVersion2(Migrator migrator) async {
    for (final column in [shops.devices, shops.used, shops.repair, shops.software, shops.topup]) {
      await migrator.addColumn(shops, column);
    }
    for (final column in [
      employees.role,
      employees.isSuspended,
      employees.pinIsTemporary,
      employees.seeCost,
      employees.sellBelowPrice,
      employees.discountAboveLimit,
      employees.changeInvoice,
      employees.refund,
      employees.adjustQuantity,
      employees.useCashBox,
      employees.seeOthersSales,
      employees.seeDebts,
      employees.changeExchangeRate,
      employees.seePasscodes,
      employees.exportData,
    ]) {
      await migrator.addColumn(employees, column);
    }
    await migrator.createTable(settledChanges);
    await migrator.createIndex(settledChangesByChange);
    await migrator.createIndex(fieldChangesByReplaced);
    await _guard('settled_changes');
  }

  /// The exchange rate and the settings of the currency (S-002).
  Future<void> _toVersion3(Migrator migrator) async {
    for (final column in [shops.rateInUse, shops.cashRounding, shops.showOldPounds]) {
      await migrator.addColumn(shops, column);
    }
    await migrator.addColumn(branches, branches.customerSees);
    await migrator.createTable(exchangeRates);
    await _guard('exchange_rates');
  }

  Future<void> _guard(String table) async {
    for (final change in ['UPDATE', 'DELETE']) {
      await customStatement(
        'CREATE TRIGGER ${table}_no_${change.toLowerCase()} BEFORE $change ON $table '
        "BEGIN SELECT raise(ABORT, '$table is insert-only'); END",
      );
    }
  }
}
