@Timeout(Duration(minutes: 2))
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_server/mahalli_server.dart';
import 'package:test/test.dart';

import 'support/support.dart';

/// A program that is ended without a warning, as a power cut ends it.
final class Program {
  Program._(this.lines);

  static Future<Program> start(List<String> arguments) async {
    final process = await Process.start(Platform.resolvedExecutable, ['run', ...arguments]);
    unawaited(process.stderr.transform(utf8.decoder).forEach(printOnFailure));
    final program = Program._(process.stdout.transform(utf8.decoder).transform(const LineSplitter()).asBroadcastStream());
    final said = await program.lines.firstWhere((line) => line.contains('pid ')).timeout(const Duration(seconds: 60));
    program._pid = int.parse(said.split('pid ').last);
    return program;
  }

  final Stream<String> lines;
  late final int _pid;

  Future<String> line(String start) => lines.firstWhere((line) => line.startsWith(start)).timeout(const Duration(seconds: 60));

  Future<void> kill() async {
    expect(Process.killPid(_pid, ProcessSignal.sigkill), isTrue);
    await lines.drain<void>();
  }
}

/// A device whose secrets the worker program can read.
Future<void> shareSecrets(TestDevice device) async =>
    File('${device.folder.path}/secrets.json').writeAsStringSync(jsonEncode(device.secrets.values));

Future<void> expectWhole(TestDevice device) async {
  expect(await device.rows('PRAGMA integrity_check'), [
    {'integrity_check': 'ok'},
  ]);
  final own = 'device = (SELECT device FROM this_device)';
  final numbers = [for (final row in await device.rows('SELECT number FROM operations WHERE $own ORDER BY number')) row['number']! as int];
  expect(numbers, [for (var i = 1; i <= numbers.length; i += 1) i]);

  // Every entry has its operation, and every operation that issues one has its entry, in one unbroken series.
  final entries = await device.rows('SELECT operation, counter FROM trial_entries WHERE $own ORDER BY counter');
  final issuing = await device.rows("SELECT number FROM operations WHERE $own AND body LIKE '{\"kind\":\"trial_entry.%' ORDER BY number");
  expect([for (final entry in entries) entry['operation']], [for (final row in issuing) row['number']]);
  expect([for (final entry in entries) entry['counter']], [for (var i = 1; i <= entries.length; i += 1) i]);
}

void main() {
  final random = Random();

  test('a program killed while it saves leaves whole documents and an unbroken series', () async {
    final (_, [device]) = await shopOn(1);
    await shareSecrets(device);
    await device.shop.close();
    var known = 0;
    for (var round = 0; round < 6; round += 1) {
      final program = await Program.start(['test/support/worker.dart', 'issue', device.folder.path]);
      await program.line('issued ');
      await Future<void>.delayed(Duration(milliseconds: 20 + random.nextInt(400)));
      await program.kill();
      expect(await device.restart(), isA<ShopReady>());
      await expectWhole(device);
      final count = (await device.shop.entries.watch().first).length;
      expect(count, greaterThan(known));
      known = count;
      await device.shop.close();
    }
    await device.restart();
  });

  test('devices and a server killed during exchanges end up equal, with nothing lost and nothing twice', () async {
    final folder = temporaryFolder('server');
    final serve = ['mahalli_server:server', 'serve', '--data', '${folder.path}/data', '--keys', '${folder.path}/keys'];
    final port = await _freePort();
    Future<Program> startServer() async {
      final program = await Program.start([...serve, '--port', '$port']);
      return program;
    }

    final storage = ServerStorage(data: Directory('${folder.path}/data'), keys: Directory('${folder.path}/keys'), now: DateTime.now);
    final code = storage.vendor.createShop('Al-Noor');
    storage.close();
    final address = Uri.parse('http://127.0.0.1:$port');
    var server = await startServer();

    final secrets = [MemorySecrets(), MemorySecrets()];
    final folders = [temporaryFolder('device'), temporaryFolder('device')];
    Future<Shop> open(int i) async =>
        ((await DeviceStore(folder: folders[i], secrets: secrets[i], uptime: testUptime, pinCheck: quickPinCheck).open()) as ShopReady)
            .shop;

    final first = await DeviceStore(
      folder: folders[0],
      secrets: secrets[0],
      uptime: testUptime,
      pinCheck: quickPinCheck,
    ).createShop(shopName: 'محل النور', ownerName: 'أحمد', ownerPin: ownerPin);
    await first.connect(server: address, code: code);
    await first.sync.run();
    final second = await DeviceStore(
      folder: folders[1],
      secrets: secrets[1],
      uptime: testUptime,
      pinCheck: quickPinCheck,
    ).joinShop(server: address, code: await first.newJoiningCode());
    await second.sync.run();
    await first.close();
    await second.close();
    for (final i in [0, 1]) {
      File('${folders[i].path}/secrets.json').writeAsStringSync(jsonEncode(secrets[i].values));
    }

    for (var round = 0; round < 3; round += 1) {
      final programs = await Future.wait([
        for (final folder in folders) Program.start(['test/support/worker.dart', 'issue', folder.path]),
      ]);
      await Future.wait([for (final program in programs) program.line('issued ')]);
      await Future<void>.delayed(Duration(milliseconds: 100 + random.nextInt(500)));
      await server.kill();
      server = await startServer();
      await Future<void>.delayed(Duration(milliseconds: 1500 + random.nextInt(1000)));
      await Future.wait([for (final program in programs) program.kill()]);
      await server.kill();
      server = await startServer();
    }

    final shops = [await open(0), await open(1)];
    for (var round = 0; round < 2; round += 1) {
      for (final shop in shops) {
        await shop.sync.run();
      }
    }
    Future<String> rows(Shop shop, String sql) async => '${[for (final row in await shop.database.customSelect(sql).get()) row.data]}';
    for (final sql in [
      'SELECT device, number, fingerprint FROM operations ORDER BY device, number',
      'SELECT * FROM trial_entries ORDER BY id',
      'SELECT * FROM receipts ORDER BY device, number',
      'SELECT * FROM employees',
    ]) {
      expect(await rows(shops[0], sql), await rows(shops[1], sql));
    }
    for (final letter in ['A', 'B']) {
      final counters = [
        for (final entry in await shops[0].entries.watch().first)
          if (entry.number.series == letter) entry.number.counter,
      ]..sort();
      expect(counters, isNotEmpty);
      expect(counters, [for (var i = 1; i <= counters.length; i += 1) i]);
    }
    for (final shop in shops) {
      await shop.close();
    }
    await server.kill();
    for (final folder in [folder, ...folders]) {
      folder.deleteSync(recursive: true);
    }
  });

  test('a program killed during a wrong attempt still counted it', () async {
    final (_, [device]) = await shopOn(1);
    // A PIN set with the product's own settings, so that checking it takes long enough to be killed.
    final secrets = device.secrets;
    await device.shop.close();
    final slow = DeviceStore(
      folder: device.folder,
      secrets: secrets,
      uptime: testUptime,
      pinCheck: const PinCheck(memory: 65536, passes: 4),
      inBackground: false,
    );
    final shop = ((await slow.open()) as ShopReady).shop;
    await shop.people.setPin(by: device.person, employee: device.person.id, pin: ownerPin);
    await shop.close();
    await shareSecrets(device);

    for (var failures = 1; failures <= 5; failures += 1) {
      final program = await Program.start(['test/support/worker.dart', 'wrong-pin', device.folder.path]);
      await program.line('counted');
      await program.kill();
      await device.restart();
      expect((await device.rows('SELECT failures FROM sign_in_attempts')).single['failures'], failures);
      final left = await device.shop.people.waitLeft(device.person.id);
      expect(left, failures < 5 ? Duration.zero : greaterThan(const Duration(seconds: 20)));
      await device.shop.close();
    }
    await device.restart();
  });
}

Future<int> _freePort() async {
  final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final port = socket.port;
  await socket.close();
  return port;
}
