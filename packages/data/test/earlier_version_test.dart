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

/// What earlier versions wrote opens in this one: the walking skeleton (`fixtures/skeleton-shop.*`, AC-25 of S-001) and
/// S-001 (`fixtures/staff-shop.*`, AC-25 of S-002). Every version that is released adds one.
void main() {
  _opens('skeleton-shop', version: 1, _expectSkeletonShop);
  _opens('staff-shop', version: 2, _expectStaffShop);
}

/// Nobody had chosen anything about the currencies yet.
Future<void> _expectFirstValues(TestDevice device) async {
  final now = await device.shop.currency.watch().first;
  expect(now.latest, isEmpty);
  expect((now.inUse, now.rounding.key, now.showsOldPounds), (RateKind.market, 'nearest:10', false));
  expect(now.customerSees.values, [CustomerSees.poundsOnly]);
  expect(await device.shop.currency.watchHistory().first, isEmpty);
}

Future<void> _expectSkeletonShop(TestDevice device) async {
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
  await _expectFirstValues(device);
}

Future<void> _expectStaffShop(TestDevice device) async {
  final people = await device.shop.people.watch().first;
  expect(
    {for (final person in people) (person.name, person.role, person.isSuspended, person.pinIsTemporary)},
    {
      ('أحمد', Role.owner, false, false),
      ('سامر', Role.seller, false, false),
      ('منى', Role.branchManager, false, false),
      // The owner made an accountant a seller, while the manager gave them one permission on the other device.
      ('هدى', Role.seller, false, true),
      ('ليث', Role.technician, true, true),
    },
  );
  Set<Permission> of(String name) => people.firstWhere((person) => person.name == name).permissions;
  expect(of('سامر'), {...usualPermissions(Role.seller), Permission.refund});
  expect(of('هدى'), {...usualPermissions(Role.seller), Permission.discountAboveLimit});
  expect(await device.shop.people.watchDifferences().first, isEmpty, reason: 'the owner had looked at it');
  final entries = await device.shop.entries.watch().first;
  expect(
    {for (final entry in entries) '${entry.number} ${entry.amount.minor} ${entry.issuer}'},
    {'A-000001 126000 أحمد', 'A-000002 75050 سامر', 'A-000003 -75050 أحمد', 'B-000001 9900 أحمد'},
  );
  await _expectFirstValues(device);
}

void _opens(String name, Future<void> Function(TestDevice device) expectShop, {required int version}) => group(name, () {
  final fixture = jsonDecode(File('test/fixtures/$name.json').readAsStringSync()) as Map<String, Object?>;

  Future<TestDevice> openEarlier() async {
    final server = TestServer();
    final device = TestDevice(server: server);
    addTearDown(() async {
      await device.dispose();
      server.dispose();
    });
    File('test/fixtures/$name.db').copySync('${device.folder.path}/shop.db');
    device.secrets.values.addAll((fixture['secrets']! as Map).cast<String, String>());
    expect(await device.restart(), isA<ShopReady>());
    return device;
  }

  test('the database: the same people, entries and PINs, and a copy of the file as it was', () async {
    final device = await openEarlier();
    await expectShop(device);
    final people = await device.shop.people.watch().first;
    expect(await device.shop.people.isPresentPin(people.first.id, ownerPin), isTrue);
    final seller = people.firstWhere((person) => person.name == 'سامر');
    expect(await device.shop.people.isPresentPin(seller.id, '7315'), isTrue);

    final copy = File('${device.folder.path}/shop.db${ShopDatabase.copySuffix}');
    expect(latin1.decode(copy.readAsBytesSync()), isNot(contains('trial_entries')), reason: 'the copy is encrypted');
    final db = openEncryptedDatabase(copy.path, DatabaseKey.parse(device.secrets.values['database_key']!));
    expect(db.select('PRAGMA user_version').single.values.single, version);
    expect(db.select('SELECT count(*) FROM trial_entries').single.values.single, 4);
    db.close();

    // The next start has nothing to do, and work goes on.
    final before = copy.lastModifiedSync();
    await device.restart();
    expect(copy.lastModifiedSync(), before);
    await device.shop.people.change(by: people.first, employee: seller.id, role: Role.technician);
    expect((await device.staff(seller.id)).permissions, {Permission.seePasscodes});
    device.person = people.first;
    await device.rate(15750);
    expect((await device.shop.currency.watch().first).rateInUse!.rate, rateOf(15750));
    await device.shop.currency.changeRounding(by: device.person, step: 50);
    expect((await device.shop.currency.watch().first).rounding.key, 'nearest:50');
  });

  test('the database has the same tables, columns, guards and indexes as a new one', () async {
    final device = await openEarlier();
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
    final device = await openEarlier();
    await device.shop.close();
    for (final suffix in ['', '-wal', '-shm']) {
      final file = File('${device.folder.path}/shop.db$suffix');
      if (file.existsSync()) file.deleteSync();
    }
    File('test/fixtures/$name.db').copySync('${device.folder.path}/shop.db');
    File('${device.folder.path}/shop.db${ShopDatabase.copySuffix}').writeAsStringSync('half a copy');
    expect(await device.restart(), isA<ShopReady>());
    await expectShop(device);
  });

  test('the log: its operations give the same shop', () async {
    final server = TestServer();
    final device = TestDevice(server: server);
    addTearDown(() async {
      await device.dispose();
      server.dispose();
    });
    await device.createShop();
    final path = '${device.folder.path}/log.db';
    final db = ShopDatabase.open(path, DatabaseKey.random());
    final migrated = await openEarlier();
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
    for (final table in ['shops', 'branches', 'employees', 'exchange_rates', 'trial_entries', 'audit_log', 'settled_changes']) {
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
});
