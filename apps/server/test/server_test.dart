import 'dart:convert';
import 'dart:io';

import 'package:mahalli_server/mahalli_server.dart';
import 'package:mahalli_sync/mahalli_sync.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  late Directory folder;
  late ServerStorage storage;
  late SyncService service;
  late Handler api;
  late DateTime clock;
  final lines = <String>[];

  void start() {
    storage = ServerStorage(data: Directory('${folder.path}/data'), keys: Directory('${folder.path}/keys'), now: () => clock);
    service = SyncService(storage);
    api = httpApi(service, log: lines.add);
  }

  setUp(() {
    clock = DateTime.utc(2026, 12, 23, 10);
    folder = Directory.systemTemp.createTempSync('mahalli-server-');
    lines.clear();
    start();
  });
  tearDown(() {
    storage.close();
    folder.deleteSync(recursive: true);
  });

  final ids = IdMaker(now: DateTime.now);

  Future<Response> send(String method, String path, {String? token, Object? body}) async => await api(
    Request(
      method,
      Uri.parse('http://localhost/v1/$path'),
      headers: {if (token != null) 'authorization': 'Bearer $token'},
      body: body is List<int> ? body : jsonEncode(body),
    ),
  );

  Future<Map<String, Object?>> answer(Response response) async => jsonDecode(await response.readAsString()) as Map<String, Object?>;

  Future<({RecordId device, String token, String series})> join(String code, {bool bringsShop = false, RecordId? device}) async {
    final id = device ?? ids.next();
    final response = await send('POST', 'join', body: {'code': code, 'device': '$id', 'bringsShop': bringsShop});
    final body = await answer(response);
    if (response.statusCode != 200) throw JoinRefused(JoinRefusal.values.byName(body['refused']! as String));
    return (device: id, token: body['token']! as String, series: body['series']! as String);
  }

  Matcher refused(JoinRefusal reason) => throwsA(isA<JoinRefused>().having((e) => e.reason, 'reason', reason));

  Operation operation(RecordId device, int number, {String body = '{}'}) =>
      Operation.seal(device: device, number: number, format: 1, made: Stamp(number), madeAt: clock, body: body);

  Future<ExchangeReply> exchange(String token, List<Operation> operations, {int? after = 0, Duration wait = Duration.zero}) async {
    final response = await send(
      'POST',
      'exchange',
      token: token,
      body: ExchangeRequest(operations: operations, after: after, wait: wait).pack(),
    );
    expect(response.statusCode, 200);
    return ExchangeReply.unpack(await response.read().expand((chunk) => chunk).toList());
  }

  Future<String> nextCode(String token) async => (await answer(await send('POST', 'codes', token: token)))['code']! as String;

  group('joining', () {
    test('the first device brings the shop and is A; the next ones get the next free letters', () async {
      final first = await join(storage.vendor.createShop('Al-Noor'), bringsShop: true);
      expect(first.series, 'A');
      expect((await join(await nextCode(first.token))).series, 'B');
      expect((await join(await nextCode(first.token))).series, 'C');
    });

    test('one code used by two devices at the same moment takes in exactly one', () async {
      final first = await join(storage.vendor.createShop('Al-Noor'), bringsShop: true);
      final code = await nextCode(first.token);
      final results = await Future.wait([
        for (var i = 0; i < 2; i += 1)
          join(code).then<Object>((joined) => joined.series, onError: (Object error) => (error as JoinRefused).reason),
      ]);
      expect(results, unorderedEquals(['B', JoinRefusal.usedCode]));
    });

    test('a code ends after 15 minutes', () async {
      final first = await join(storage.vendor.createShop('Al-Noor'), bringsShop: true);
      final code = await nextCode(first.token);
      clock = clock.add(const Duration(minutes: 15, seconds: 1));
      await expectLater(join(code), refused(JoinRefusal.expiredCode));
      await expectLater(join('ABCDEFGH'), refused(JoinRefusal.unknownCode));
      await expectLater(join('?'), refused(JoinRefusal.unknownCode));
    });

    test('a device whose answer was lost may ask again, until it has exchanged', () async {
      final first = await join(storage.vendor.createShop('Al-Noor'), bringsShop: true);
      final code = await nextCode(first.token);
      final lost = await join(code);
      final again = await join(code, device: lost.device);
      expect(again.series, 'B');
      expect((await send('GET', 'devices', token: lost.token)).statusCode, 401, reason: 'the lost token is replaced');
      await exchange(again.token, const []);
      await expectLater(join(code, device: lost.device), refused(JoinRefusal.usedCode));
    });

    test('a device with a shop cannot join another, and a first code needs a shop', () async {
      final opening = storage.vendor.createShop('Al-Noor');
      await expectLater(join(opening), refused(JoinRefusal.codeIsForAFirstDevice));
      final first = await join(opening, bringsShop: true);
      await expectLater(join(await nextCode(first.token), bringsShop: true), refused(JoinRefusal.deviceHasAShop));
    });
  });

  group('the log', () {
    test('takes operations in order, counts a repeat once, and refuses a gap and a copied device', () async {
      final device = await join(storage.vendor.createShop('Al-Noor'), bringsShop: true);
      expect((await exchange(device.token, [for (var n = 1; n <= 3; n += 1) operation(device.device, n)])).have, 3);
      expect((await exchange(device.token, [for (var n = 2; n <= 4; n += 1) operation(device.device, n)])).have, 4);

      final gap = await exchange(device.token, [operation(device.device, 6)]);
      expect((gap.refusal, gap.have), (ExchangeRefusal.gap, 4));
      final copied = await exchange(device.token, [operation(device.device, 4, body: '{"other":1}'), operation(device.device, 5)]);
      expect((copied.refusal, copied.have), (ExchangeRefusal.copiedDevice, 4));

      final own = await exchange(device.token, const []);
      expect([for (final entry in own.log) (entry as OwnEntry).number], [1, 2, 3, 4]);
    });

    test('stamps only grow, also after a restart with a clock that went back', () async {
      final device = await join(storage.vendor.createShop('Al-Noor'), bringsShop: true);
      await exchange(device.token, [operation(device.device, 1), operation(device.device, 2)]);
      storage.close();
      clock = clock.subtract(const Duration(days: 2));
      start();
      final reply = await exchange(device.token, [operation(device.device, 3)]);
      final stamps = [for (final entry in reply.log) entry.received.value];
      expect(stamps, hasLength(3));
      expect(stamps, orderedEquals([...stamps]..sort()));
      expect(stamps.toSet(), hasLength(3));
    });

    test('a request that waits is answered as soon as there is news', () async {
      final first = await join(storage.vendor.createShop('Al-Noor'), bringsShop: true);
      final second = await join(await nextCode(first.token));
      final waiting = exchange(second.token, const [], wait: const Duration(seconds: 20));
      await pumpEventQueue();
      await exchange(first.token, [operation(first.device, 1)]);
      final reply = await waiting.timeout(const Duration(seconds: 2));
      expect((reply.log.single as ForeignEntry).operation.device, first.device);
      expect(reply.toTheEnd, isTrue);
    });

    test('a long log comes in pages, and only the last one says it is the end', () async {
      final first = await join(storage.vendor.createShop('Al-Noor'), bringsShop: true);
      final second = await join(await nextCode(first.token));
      final body = jsonEncode('x' * 100000);
      for (var n = 1; n <= 15; n += 1) {
        await exchange(first.token, [operation(first.device, n, body: body)]);
      }
      var after = 0;
      final ends = <bool>[];
      do {
        final reply = await exchange(second.token, const [], after: after);
        after = reply.log.last.position;
        ends.add(reply.toTheEnd);
      } while (!ends.last);
      expect(ends, [false, false, true]);
      expect(after, 15);
    });
  });

  group('shops are kept apart', () {
    test('no request of one shop reaches another', () async {
      final ours = await join(storage.vendor.createShop('Al-Noor'), bringsShop: true);
      final theirs = await join(storage.vendor.createShop('Al-Amal'), bringsShop: true);
      await exchange(theirs.token, [operation(theirs.device, 1, body: '"their secret"')]);

      expect((await exchange(ours.token, const [])).log, isEmpty);
      final forged = await send(
        'POST',
        'exchange',
        token: ours.token,
        body: ExchangeRequest(operations: [operation(theirs.device, 2)], after: 0).pack(),
      );
      expect(forged.statusCode, 400);
      expect((await send('POST', 'devices/remove', token: ours.token, body: {'device': '${theirs.device}'})).statusCode, 404);
      final listed = (await answer(await send('GET', 'devices', token: ours.token)))['devices']! as List<Object?>;
      expect(listed, hasLength(1));
      expect((await join(await nextCode(ours.token))).series, 'B', reason: 'a code opens the shop of the device that asked for it');
      expect((await exchange(theirs.token, const [])).log, hasLength(1));
    });

    test('without a token, or with a made-up one, nothing answers', () async {
      for (final (method, path) in [
        ('POST', 'exchange'),
        ('POST', 'codes'),
        ('GET', 'devices'),
        ('POST', 'devices/remove'),
        ('GET', 'anything'),
      ]) {
        expect((await send(method, path, body: const <String, Object?>{})).statusCode, 401, reason: path);
        expect(
          (await send(method, path, token: DeviceToken.make(), body: const <String, Object?>{})).statusCode,
          401,
          reason: path,
        );
      }
    });

    test('the files show nothing without their keys, and the keys live elsewhere', () async {
      final device = await join(storage.vendor.createShop('Al-Noor'), bringsShop: true);
      await exchange(device.token, [operation(device.device, 1, body: '"Mohammad Al-Khatib"')]);
      storage.close();
      final files = Directory('${folder.path}/data').listSync().whereType<File>().toList();
      expect(files, hasLength(greaterThanOrEqualTo(2)));
      for (final file in files) {
        expect(latin1.decode(file.readAsBytesSync()), isNot(anyOf(contains('Khatib'), contains('Al-Noor'))));
      }
      expect(
        () => ServerStorage(data: Directory('${folder.path}/data'), keys: Directory('${folder.path}/data/keys'), now: DateTime.now),
        throwsArgumentError,
      );
      start();
    });

    test('a file of another version is refused by name', () async {
      final device = await join(storage.vendor.createShop('Al-Noor'), bringsShop: true);
      await exchange(device.token, const []);
      storage.close();
      final key = DatabaseKey.parse(File('${folder.path}/keys/shop-1.key').readAsStringSync());
      openEncryptedDatabase('${folder.path}/data/shop-1.db', key)
        ..userVersion = 99
        ..close();
      start();
      final identity = storage.vendor.identify(device.token)!;
      expect(
        () => storage.shopOf(identity),
        throwsA(isA<StateError>().having((e) => e.message, 'message', allOf(contains('shop-1.db'), contains('99')))),
      );
    });
  });

  test('a removed device hands over what it holds, gets nothing, and its late operations are marked', () async {
    final first = await join(storage.vendor.createShop('Al-Noor'), bringsShop: true);
    final lost = await join(await nextCode(first.token));
    await exchange(first.token, [operation(first.device, 1)]);
    expect((await send('POST', 'devices/remove', token: first.token, body: {'device': '${lost.device}'})).statusCode, 200);

    final reply = await exchange(lost.token, [operation(lost.device, 1)]);
    expect((reply.removed, reply.have, reply.log.length), (true, 1, 0));
    expect((await send('POST', 'codes', token: lost.token)).statusCode, 403);
    final late = (await exchange(first.token, const [], after: 1)).log.single as ForeignEntry;
    expect(late.afterRemoval, isTrue);
  });

  test('the log of requests holds no token, no code and no content', () async {
    final code = storage.vendor.createShop('Al-Noor');
    final device = await join(code, bringsShop: true);
    await exchange(device.token, [operation(device.device, 1, body: '"secret"')]);
    final text = lines.join('\n');
    expect(lines, hasLength(2));
    expect(text, allOf(isNot(contains(device.token)), isNot(contains(code)), isNot(contains('secret'))));
  });
}
