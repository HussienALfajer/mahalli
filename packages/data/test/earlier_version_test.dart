import 'dart:convert';
import 'dart:io';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_data/src/applier.dart';
import 'package:mahalli_data/src/database.dart';
import 'package:mahalli_data/src/tables.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:test/test.dart';

import 'support/support.dart';

/// AC-25: what the walking skeleton wrote (`fixtures/skeleton-shop.*`) opens in this version.
void main() {
  final fixture = jsonDecode(File('test/fixtures/skeleton-shop.json').readAsStringSync()) as Map<String, Object?>;

  Future<TestDevice> openSkeleton() async {
    final server = TestServer();
    final device = TestDevice(server: server);
    addTearDown(() async {
      await device.dispose();
      server.dispose();
    });
    File('test/fixtures/skeleton-shop.db').copySync('${device.folder.path}/shop.db');
    device.secrets.values.addAll((fixture['secrets']! as Map).cast<String, String>());
    expect(await device.restart(), isA<ShopReady>());
    return device;
  }

  Future<void> expectSkeletonShop(TestDevice device) async {
    final people = await device.shop.people.watch().first;
    expect(
      [for (final person in people) (person.name, person.role, person.isSuspended, person.pinIsTemporary)],
      [('أحمد', Role.owner, false, false), ('سامر', Role.seller, false, false)],
    );
    expect(people.first.permissions, Permission.values.toSet());
    expect(people.last.permissions, usualPermissions(Role.seller));
    final entries = await device.shop.entries.watch().first;
    expect(
      {for (final entry in entries) '${entry.number} ${entry.amount.minor} ${entry.issuer}'},
      {'A-000001 126000 أحمد', 'A-000002 75050 سامر', 'A-000003 -75050 أحمد', 'B-000001 9900 أحمد'},
    );
    expect(await device.shop.watchFeatures().first, ShopFeatures.all);
  }

  test('the database: the same people, entries and PINs, and a copy of the file as it was', () async {
    final device = await openSkeleton();
    await expectSkeletonShop(device);
    final people = await device.shop.people.watch().first;
    expect(await device.shop.people.isPresentPin(people.first.id, ownerPin), isTrue);
    expect(await device.shop.people.isPresentPin(people.last.id, '7315'), isTrue);

    final copy = File('${device.folder.path}/shop.db${ShopDatabase.copySuffix}');
    expect(latin1.decode(copy.readAsBytesSync()), isNot(contains('trial_entries')), reason: 'the copy is encrypted');
    final db = openEncryptedDatabase(copy.path, DatabaseKey.parse(device.secrets.values['database_key']!));
    expect(db.select('PRAGMA user_version').single.values.single, 1);
    expect(db.select('SELECT count(*) FROM trial_entries').single.values.single, 4);
    db.close();

    // The next start has nothing to do, and work goes on.
    final before = copy.lastModifiedSync();
    await device.restart();
    expect(copy.lastModifiedSync(), before);
    await device.shop.people.change(by: people.first, employee: people.last.id, role: Role.technician);
    expect((await device.staff(people.last.id)).permissions, {Permission.seePasscodes});
  });

  test('the database has the same tables, columns, guards and indexes as a new one', () async {
    final device = await openSkeleton();
    final (_, [fresh]) = await shopOn(1);
    Future<String> shape(TestDevice device) async {
      final lines = <String>[];
      for (final table in [...insertOnlyTables, ...currentValueTables, ...localTables]) {
        final columns = await device.rows('SELECT name, type, "notnull", dflt_value, pk FROM pragma_table_info(\'$table\') ORDER BY name');
        lines.add('$table $columns');
      }
      final others = await device.rows(
        "SELECT type, name, tbl_name, sql FROM sqlite_master WHERE type IN ('index', 'trigger') AND sql IS NOT NULL ORDER BY name",
      );
      return [...lines, ...others.map((row) => '$row')].join('\n');
    }

    expect(await shape(device), await shape(fresh));
  });

  test('the update cut off by a power cut starts again', () async {
    final device = await openSkeleton();
    await device.shop.close();
    for (final suffix in ['', '-wal', '-shm']) {
      final file = File('${device.folder.path}/shop.db$suffix');
      if (file.existsSync()) file.deleteSync();
    }
    File('test/fixtures/skeleton-shop.db').copySync('${device.folder.path}/shop.db');
    File('${device.folder.path}/shop.db${ShopDatabase.copySuffix}').writeAsStringSync('half a copy');
    expect(await device.restart(), isA<ShopReady>());
    await expectSkeletonShop(device);
  });

  test('the log: an operation of format 1 gives the same shop', () async {
    final server = TestServer();
    final device = TestDevice(server: server);
    addTearDown(() async {
      await device.dispose();
      server.dispose();
    });
    await device.createShop();
    final path = '${device.folder.path}/log.db';
    final db = ShopDatabase.open(path, DatabaseKey.random());
    final migrated = await openSkeleton();
    await db.transaction(() async {
      for (final item in (fixture['operations']! as List).cast<Map<String, Object?>>()) {
        final hex = item['device']! as String;
        final id = [8, 13, 18, 23].fold(hex, (text, at) => '${text.substring(0, at)}-${text.substring(at)}');
        final operation = Operation.seal(
          device: RecordId.parse(id),
          number: item['number']! as int,
          format: item['format']! as int,
          made: Stamp(item['made']! as int),
          madeAt: DateTime.fromMicrosecondsSinceEpoch(item['made_at']! as int, isUtc: true),
          body: item['body']! as String,
        );
        expect(operation.fingerprint, item['fingerprint']);
        await Applier(db).apply(operation);
      }
    });
    for (final table in ['shops', 'branches', 'employees', 'trial_entries', 'audit_log', 'field_changes']) {
      // The order of the columns differs between a new file and an updated one.
      final columns = [
        for (final row in await migrated.rows("SELECT name FROM pragma_table_info('$table') ORDER BY name")) '"${row['name']}"',
      ].join(', ');
      final sql = 'SELECT $columns FROM $table ORDER BY id';
      final rows = [for (final row in await db.customSelect(sql).get()) row.data];
      expect('$rows', '${await migrated.rows(sql)}', reason: table);
    }
    await db.close();
  });
}
