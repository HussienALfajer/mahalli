@Timeout(Duration(minutes: 2))
library;

import 'dart:math';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:test/test.dart';

import 'support/program.dart';
import 'support/support.dart';

/// The tests that kill a program are in files of their own, so that they run at the same time.
void main() {
  final random = Random();
  late final String worker;
  setUpAll(() async => worker = await Program.build('test/support/worker.dart'));

  test('a program killed while it saves leaves whole documents and an unbroken series', () async {
    final (_, [device]) = await shopOn(1);
    await shareSecrets(device);
    await device.shop.close();
    var known = 0;
    for (var round = 0; round < 6; round += 1) {
      final program = await Program.start(worker, ['issue', device.folder.path]);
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
}
