@Timeout(Duration(minutes: 2))
library;

import 'dart:math';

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
    await shop.people.changeOwnPin(by: device.person, present: ownerPin, pin: ownerPin);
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

  test('AC-10: a program killed while an own PIN is saved leaves the temporary one to be replaced, or the new one', () async {
    final (_, [device]) = await shopOn(1);
    final (seller, _) = await device.addStaff('سامر');
    await shareSecrets(device);
    await device.shop.close();
    final random = Random();
    final seen = <bool>{};
    for (var round = 0; round < 12 || (seen.length < 2 && round < 40); round += 1) {
      final program = await Program.start(worker, ['own-pin', device.folder.path]);
      final said = <String>[];
      final listening = program.lines.listen(said.add);
      await program.line('temporary');
      await Future<void>.delayed(Duration(milliseconds: random.nextInt(120)));
      await program.kill();
      await listening.cancel();
      await device.restart();
      await expectWhole(device);
      final now = await device.staff(seller.id);
      seen.add(now.pinIsTemporary);
      if (now.pinIsTemporary) {
        expect(await device.shop.people.isPresentPin(seller.id, '7315'), isFalse);
        // After "own" the next temporary PIN was saved and the program ended before it could say it.
        if (said.last.startsWith('temporary')) {
          final pin = said.last.split(' ').last;
          final result = await device.shop.people.signIn(seller.id, pin);
          expect((result as SignedIn).employee.pinIsTemporary, isTrue);
        }
      } else {
        expect(await device.shop.people.signIn(seller.id, '7315'), isA<SignedIn>());
      }
      await device.shop.close();
    }
    expect(seen, {true, false}, reason: 'both sides of the save were hit');
    await device.restart();
  });
}
