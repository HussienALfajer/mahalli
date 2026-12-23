@Timeout(Duration(minutes: 2))
library;

import 'package:mahalli_data/mahalli_data.dart';
import 'package:test/test.dart';

import 'support/program.dart';
import 'support/support.dart';

/// The tests that kill a program are in files of their own, so that they run at the same time.
void main() {
  late final String worker;
  setUpAll(() async => worker = await Program.build('test/support/worker.dart'));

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
      final program = await Program.start(worker, ['wrong-pin', device.folder.path]);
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
