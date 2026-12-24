import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show TableInfo;
import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_data/src/tables.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:test/test.dart';

import 'support/support.dart';

void main() {
  group('the schema', () {
    late List<TestDevice> devices;
    setUp(() async => (_, devices) = await shopOn(1));

    test('names every table in exactly one list, and every table is strict', () async {
      final tables = await devices.single.rows(
        "SELECT name, strict FROM pragma_table_list WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
      );
      final names = [for (final table in tables) table['name']! as String];
      final lists = [...insertOnlyTables, ...currentValueTables, ...localTables];
      expect(lists.toSet(), hasLength(lists.length));
      expect(names, unorderedEquals(lists));
      expect([
        for (final table in tables)
          if (table['strict'] != 1) table['name'],
      ], isEmpty);
    });

    test('gives every table the branch, apart from the written exceptions', () async {
      for (final table in [...insertOnlyTables, ...currentValueTables, ...localTables]) {
        final columns = await devices.single.rows("SELECT name FROM pragma_table_info('$table')");
        final hasBranch = columns.any((column) => column['name'] == 'branch');
        expect(hasBranch, !tablesWithoutBranch.contains(table), reason: table);
      }
    });

    test('has the columns that operations carry, and only those', () async {
      const origin = ['device', 'operation', 'made', 'made_at'];
      for (final MapEntry(key: table, value: columns) in syncedTables.entries) {
        final TableInfo<dynamic, dynamic> info = devices.single.shop.database.allTables.firstWhere((t) => t.actualTableName == table);
        final expected = [...columns.keys, if (tablesWithOrigin.contains(table)) ...origin];
        expect(info.$columns.map((column) => column.name), unorderedEquals(expected), reason: table);
      }
      for (final MapEntry(key: table, value: fields) in changeableFields.entries) {
        expect(syncedTables[table]!.keys, containsAll(fields));
        expect(currentValueTables, contains(table));
      }
    });
  });

  test('a row of an insert-only table cannot be changed, deleted or replaced, through any of its unique keys', () async {
    final (_, [device, other]) = await shopOn(2);
    await device.shop.entries.issue(by: device.person, description: 'شاحن', amount: const Money(2500, Currency.syp));
    await device.shop.people.change(by: device.person, employee: device.person.id, name: 'أبو أحمد');
    await device.rate(15750);
    final (seller, _) = await device.addStaff('سامر');
    final (manager, _) = await device.addStaff('منى', role: Role.branchManager);
    await device.shop.sync.run();
    await other.shop.sync.run();
    await device.shop.people.change(by: device.person, employee: seller.id, role: Role.technician);
    await other.shop.people.change(by: manager, employee: seller.id, role: Role.accountant);
    await device.shop.sync.run();
    await other.shop.sync.run();
    await device.shop.sync.run();
    await device.shop.people.lookedAt(by: device.person, employee: seller.id, seen: await device.shop.people.watchDifferences().first);
    await device.shop.sync.run();
    await other.shop.sync.run();
    final db = device.shop.database;

    for (final table in insertOnlyTables) {
      final before = await device.rows('SELECT * FROM $table ORDER BY rowid');
      expect(before, isNotEmpty, reason: '$table needs a row to protect');
      final columns = before.first.keys.toList();

      Future<void> refused(String sql) => expectLater(db.customStatement(sql), throwsA(anything), reason: sql);
      await refused('UPDATE $table SET ${columns.last} = ${columns.last}');
      await refused('DELETE FROM $table');

      final keys = await device.rows("SELECT name FROM pragma_index_list('$table') WHERE \"unique\" = 1");
      final keyColumns = [
        for (final key in keys)
          [for (final column in await device.rows("SELECT name FROM pragma_index_info('${key['name']}')")) column['name']! as String],
        [for (final column in await device.rows("SELECT name FROM pragma_table_info('$table') WHERE pk > 0")) column['name']! as String],
      ];
      expect(keyColumns, isNotEmpty);
      for (final unique in keyColumns) {
        // The same key, with every other column that belongs to another key made different.
        final others = {for (final key in keyColumns) ...key}.difference(unique.toSet());
        final values = [
          for (final column in columns)
            if (!others.contains(column)) column else column == 'arrival' || column == 'number' ? '$column + 1000' : 'randomblob(16)',
        ];
        await refused('INSERT OR REPLACE INTO $table (${columns.join(', ')}) SELECT ${values.join(', ')} FROM $table');
      }
      expect(await device.rows('SELECT * FROM $table ORDER BY rowid'), before, reason: table);
    }
  });

  test('a fraction or a text in a money column is refused', () async {
    final (_, [device]) = await shopOn(1);
    for (final amount in ['12.5', "'much'"]) {
      await expectLater(
        device.shop.database.customStatement(
          'INSERT INTO trial_entries VALUES (randomblob(16), randomblob(16), randomblob(16), 1, 1, 1, '
          "'A', 1, 'x', $amount, 'SYP', '2026-12-23', randomblob(16), NULL)",
        ),
        throwsA(predicate((error) => '$error'.contains('cannot store'))),
        reason: amount,
      );
    }
  });

  test('a rate of nothing, a fraction or a text is refused', () async {
    final (_, [device]) = await shopOn(1);
    for (final rate in ['0', '-157500000', '157.5', "'much'"]) {
      await expectLater(
        device.shop.database.customStatement(
          'INSERT INTO exchange_rates VALUES (randomblob(16), randomblob(16), randomblob(16), 1, 1, 1, '
          "'market', 'SYP', $rate, randomblob(16))",
        ),
        throwsA(predicate((error) => '$error'.contains('cannot store') || '$error'.contains('CHECK constraint'))),
        reason: rate,
      );
    }
  });

  test('the file shows no name without its key, and a missing or wrong key deletes nothing', () async {
    final (_, [device]) = await shopOn(1);
    await device.shop.entries.issue(by: device.person, description: 'Mohammad Al-Khatib', amount: const Money(1, Currency.syp));
    final key = device.secrets.values['database_key']!;

    for (final file in device.folder.listSync().whereType<File>()) {
      final text = latin1.decode(file.readAsBytesSync());
      expect(text, isNot(anyOf(contains('Khatib'), contains('trial_entries'), contains(latin1.decode(utf8.encode('أحمد'))))));
    }

    device.secrets.values.remove('database_key');
    expect(await device.restart(), isA<KeyMissing>());
    await expectLater(device.store.createShop(shopName: 'x', ownerName: 'y', ownerPin: ownerPin), throwsStateError);
    device.secrets.values['database_key'] = DatabaseKey.random().hex;
    expect(await device.restart(), isA<KeyMissing>());
    device.secrets.values['database_key'] = key;
    expect(await device.restart(), isA<ShopReady>());
    expect((await device.shop.entries.watch().first).single.description, 'Mohammad Al-Khatib');
  });

  test('starting afresh after a lost key sets the old file aside, where the key still opens it', () async {
    final (_, [device]) = await shopOn(1);
    final key = device.secrets.values.remove('database_key')!;
    await device.restart();
    await device.store.startAfresh();
    expect(await device.restart(), isA<NoShop>());
    final aside = device.folder.listSync().whereType<File>().singleWhere((file) => RegExp(r'unreadable-\d+$').hasMatch(file.path));
    final db = openEncryptedDatabase(aside.path, DatabaseKey.parse(key));
    expect(db.select('SELECT name FROM shops').single['name'], 'محل النور للموبايل');
    db.close();
    await device.createShop();
  });

  test('a file that stays busy is not a lost key: starting afresh is refused, and the key stays', () async {
    final (_, [device]) = await shopOn(1);
    final secrets = {...device.secrets.values};
    await device.shop.close();
    final other = openEncryptedDatabase('${device.folder.path}/shop.db', DatabaseKey.parse(secrets['database_key']!))
      ..execute('PRAGMA journal_mode = DELETE')
      ..execute('BEGIN EXCLUSIVE');
    await expectLater(device.store.startAfresh(), throwsA(isNot(isA<StateError>())));
    expect(device.secrets.values, secrets);
    expect(device.folder.listSync().where((file) => file.path.contains('unreadable')), isEmpty);
    other.close();
    expect(await device.restart(), isA<ShopReady>());
  });

  test('a wrong key is told from every other trouble when the database works in the background too', () async {
    final (_, [device]) = await shopOn(1);
    device.inBackground = true;
    expect(await device.restart(), isA<ShopReady>());
    device.secrets.values['database_key'] = DatabaseKey.random().hex;
    expect(await device.restart(), isA<KeyMissing>());
  });

  test('a second shop cannot be created over the first', () async {
    final (_, [device]) = await shopOn(1);
    final opened = device.store;
    await expectLater(opened.createShop(shopName: 'x', ownerName: 'y', ownerPin: ownerPin), throwsStateError);
    expect(await device.restart(), isA<ShopReady>());
  });
}
