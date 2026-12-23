import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:test/test.dart';

void main() {
  test('an identifier is a version 7 UUID that carries its time and is stored in 16 bytes', () {
    final maker = IdMaker(now: () => DateTime.utc(2026, 12, 23, 10), random: Random(1));
    final id = maker.next();
    expect('$id', matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    expect(int.parse('$id'.replaceAll('-', '').substring(0, 12), radix: 16), DateTime.utc(2026, 12, 23, 10).millisecondsSinceEpoch);
    expect(id.bytes, hasLength(16));
    expect(RecordId.fromBytes(id.bytes), id);
    expect(RecordId.parse('$id'), id);
    expect({for (var i = 0; i < 20000; i += 1) maker.next()}, hasLength(20000), reason: 'unique although the clock stands still');
    expect(() => RecordId.parse('A-000001'), throwsFormatException);
  });

  group('the hybrid clock', () {
    test('only grows when the wall clock jumps back, and follows it when it moves on', () {
      var wall = DateTime.utc(2026, 12, 23, 10);
      final clock = HybridClock(now: () => wall);
      final first = clock.tick();
      wall = wall.subtract(const Duration(hours: 3));
      final second = clock.tick();
      expect(second > first, isTrue);
      wall = DateTime.utc(2026, 12, 23, 11);
      expect(clock.tick().time, wall);
    });

    test('a stamp seen elsewhere comes before everything made after it', () {
      final clock = HybridClock(now: () => DateTime.utc(2026, 12, 23, 7));
      final seen = Stamp.at(DateTime.utc(2026, 12, 23, 10));
      clock.observe(seen);
      expect(clock.tick() > seen, isTrue);
    });

    test('a fast clock counts no later than the moment of receipt', () {
      final fast = Stamp.at(DateTime.utc(2028));
      final received = Stamp.at(DateTime.utc(2026, 12, 23));
      expect(effectiveStamp(fast, received), received);
      expect(effectiveStamp(received, fast), received);
      expect(effectiveStamp(fast, null), fast);
    });

    test('a full counter moves into the milliseconds', () {
      final clock = HybridClock(now: () => DateTime.utc(2020), last: const Stamp((5 << 16) | 0xFFFF));
      final wall = Stamp.at(DateTime.utc(2020));
      expect(clock.tick().value, wall.value);
      final stuck = HybridClock(now: () => DateTime.fromMillisecondsSinceEpoch(0), last: const Stamp((5 << 16) | 0xFFFF));
      expect(stuck.tick().value, 6 << 16);
    });
  });

  test('series run A to Z without I and O, then AA', () {
    final seen = <String>[Series.first];
    while (seen.length < 24 + 24 * 24 + 1) {
      seen.add(Series.after(seen.last));
    }
    expect(seen.take(24).join(), 'ABCDEFGHJKLMNPQRSTUVWXYZ');
    expect(seen.sublist(24, 27), ['AA', 'AB', 'AC']);
    expect(seen[24 + 24 * 24 - 1], 'ZZ');
    expect(seen.last, 'AAA');
    expect(seen.toSet(), hasLength(seen.length));
    expect(seen.any((series) => series.contains(RegExp('[IO]'))), isFalse);
    expect('${const DocumentNumber('A', 457)}', 'A-000457');
  });

  test('a joining code is read back however it is typed', () {
    final code = JoiningCode.make();
    expect(JoiningCode.read(JoiningCode.show(code)), code);
    expect(JoiningCode.read(' ${JoiningCode.show(code).toLowerCase()} '), code);
    expect(JoiningCode.read('ABCD'), isNull);
    expect(JoiningCode.read('ABCD-EFG0'), isNull, reason: 'the zero is not used in a code');
  });

  group('an operation', () {
    Operation sealed(String body) => Operation.seal(
      device: RecordId.parse('0' * 32),
      number: 1,
      format: 1,
      made: Stamp.at(DateTime.utc(2026)),
      madeAt: DateTime.utc(2026, 1, 1, 0, 0, 0, 0, 7),
      body: body,
    );

    test('survives the journey, and any change shows in its fingerprint', () {
      final operation = sealed('{"amount":"9007199254740993"}');
      final arrived = Operation.fromJson(jsonDecode(jsonEncode(operation.toJson())) as Map<String, Object?>);
      expect(arrived.isIntact, isTrue);
      expect(arrived.toJson(), operation.toJson());
      for (final (field, value) in [('number', 2), ('body', '{}'), ('made', '1'), ('madeAt', '1'), ('format', 2)]) {
        expect(Operation.fromJson({...operation.toJson(), field: value}).isIntact, isFalse, reason: field);
      }
    });

    test('a batch is cut at whole operations, holds at least one, and stays near 200 KB when compressed', () {
      final random = Random(3);
      final sale = [
        for (var i = 0; i < 4000; i += 1) sealed(jsonEncode([for (var j = 0; j < 40; j += 1) '${random.nextInt(1 << 32)}'])),
      ];
      final batch = cutBatch(sale);
      expect(batch.length, inExclusiveRange(1, sale.length));
      final packed = ExchangeRequest(operations: batch, after: 0).pack();
      expect(packed.length, lessThan(320 * 1024));
      expect(cutBatch([sealed('x' * (batchBytes * 2))]), hasLength(1));
    });

    test('a message that is damaged or unfolds to too much is refused', () {
      expect(() => ExchangeRequest.unpack([1, 2, 3]), throwsA(isA<MalformedMessage>()));
      expect(() => ExchangeRequest.unpack(packMessage(const {'after': 0})), throwsA(isA<MalformedMessage>()));
      final bomb = gzip.encode(List.filled(largestMessage + 1, 0x20));
      expect(bomb.length, lessThan(20 * 1024));
      expect(() => unpackMessage(bomb), throwsA(isA<MalformedMessage>()));
    });
  });

  group('an encrypted database', () {
    late Directory folder;
    setUp(() => folder = Directory.systemTemp.createTempSync('mahalli-sync-'));
    tearDown(() => folder.deleteSync(recursive: true));

    test('opens only with its key and shows nothing in its bytes', () {
      final path = '${folder.path}/shop.db';
      final key = DatabaseKey.random();
      openEncryptedDatabase(path, key)
        ..execute('CREATE TABLE customers (name TEXT NOT NULL) STRICT')
        ..execute("INSERT INTO customers VALUES ('Mohammad Al-Khatib')")
        ..close();
      expect(() => openEncryptedDatabase(path, DatabaseKey.random()), throwsA(isA<CannotOpenDatabase>()));
      for (final file in folder.listSync().whereType<File>()) {
        expect(latin1.decode(file.readAsBytesSync()), isNot(anyOf(contains('Khatib'), contains('customers'), contains('SQLite format'))));
      }
      final again = openEncryptedDatabase(path, DatabaseKey.parse(key.hex));
      expect(again.select('SELECT name FROM customers').single['name'], 'Mohammad Al-Khatib');
      expect(again.select('PRAGMA journal_mode').single.values.single, 'wal');
      expect(again.select('PRAGMA synchronous').single.values.single, 2);
      expect(again.select('PRAGMA foreign_keys').single.values.single, 1);
      expect(again.select('PRAGMA recursive_triggers').single.values.single, 1);
      again.close();
    });

    test('waits for a file that is busy instead of calling its key wrong', () async {
      final path = '${folder.path}/shop.db';
      final key = DatabaseKey.random();
      openEncryptedDatabase(path, key)
        ..execute('CREATE TABLE customers (name TEXT NOT NULL) STRICT')
        ..close();
      final isHeld = ReceivePort();
      await Isolate.spawn(_holdForAMoment, (path, key.hex, isHeld.sendPort));
      await isHeld.first;
      final db = openEncryptedDatabase(path, key);
      expect(db.select('SELECT count(*) AS customers FROM customers').single['customers'], 0);
      expect(db.select('PRAGMA journal_mode').single.values.single, 'wal');
      db.close();
    });

    test('says that a damaged file is damaged, not that its key is wrong', () {
      final file = File('${folder.path}/shop.db');
      final key = DatabaseKey.random();
      final db = openEncryptedDatabase(file.path, key)..execute('CREATE TABLE customers (name TEXT NOT NULL) STRICT');
      for (var i = 0; i < 100; i += 1) {
        db.execute("INSERT INTO customers VALUES ('${'x' * 400}')");
      }
      db.close();
      final whole = file.readAsBytesSync();
      file.writeAsBytesSync(whole.sublist(0, whole.length ~/ 2));
      expect(() => openEncryptedDatabase(file.path, key), throwsA(isNot(isA<CannotOpenDatabase>())));
      expect(() => openEncryptedDatabase(file.path, DatabaseKey.random()), throwsA(isA<CannotOpenDatabase>()));
    });

    test('the key never appears when it is printed', () {
      final key = DatabaseKey.random();
      expect('$key', isNot(contains(key.hex)));
    });
  });
}

/// Has the file to itself for a moment, as a copy of the application does while it closes.
void _holdForAMoment((String path, String key, SendPort isHeld) message) {
  final (path, key, isHeld) = message;
  final db = openEncryptedDatabase(path, DatabaseKey.parse(key))
    ..execute('PRAGMA journal_mode = DELETE')
    ..execute('BEGIN EXCLUSIVE');
  isHeld.send(true);
  sleep(const Duration(milliseconds: 500));
  db.close();
}
