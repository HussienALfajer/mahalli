@Timeout(Duration(minutes: 2))
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_server/mahalli_server.dart';
import 'package:test/test.dart';

import 'support/program.dart';
import 'support/support.dart';

/// The tests that kill a program are in files of their own, so that they run at the same time.
void main() {
  final random = Random();
  late final String worker;
  late final String syncServer;
  setUpAll(() async {
    worker = await Program.build('test/support/worker.dart');
    syncServer = await Program.build('../../apps/server/bin/server.dart');
  });

  test('devices and a server killed during exchanges end up equal, with nothing lost and nothing twice', () async {
    final folder = temporaryFolder('server');
    final serve = ['serve', '--data', '${folder.path}/data', '--keys', '${folder.path}/keys'];
    final port = await _freePort();
    Future<Program> startServer() async {
      final program = await Program.start(syncServer, [...serve, '--port', '$port']);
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
        for (final folder in folders) Program.start(worker, ['issue', folder.path]),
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
}

Future<int> _freePort() async {
  final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final port = socket.port;
  await socket.close();
  return port;
}
