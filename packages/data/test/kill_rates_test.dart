@Timeout(Duration(minutes: 2))
library;

import 'dart:math';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:test/test.dart';

import 'support/program.dart';
import 'support/support.dart';

/// The tests that kill a program are in files of their own, so that they run at the same time.
void main() {
  test('AC-7: a program killed while it saves two rates leaves both or neither', () async {
    final worker = await Program.build('test/support/worker.dart');
    final random = Random();
    final (_, [device]) = await shopOn(1);
    await shareSecrets(device);
    await device.shop.close();
    var known = 0;
    for (var round = 0; round < 12; round += 1) {
      final program = await Program.start(worker, ['rates', device.folder.path]);
      await program.line('recorded ');
      await Future<void>.delayed(Duration(milliseconds: random.nextInt(200)));
      await program.kill();
      expect(await device.restart(), isA<ShopReady>());
      await expectWhole(device);
      final saves = <int, Set<String>>{};
      for (final row in await device.rows('SELECT operation, kind FROM exchange_rates')) {
        saves.putIfAbsent(row['operation']! as int, () => {}).add(row['kind']! as String);
      }
      expect(saves.length, greaterThan(known));
      expect(saves.values, everyElement({for (final kind in RateKind.values) kind.name}));
      final audited = await device.rows("SELECT 1 FROM audit_log WHERE event LIKE 'exchange_rate.%'");
      expect(audited, hasLength(saves.length * 2));
      known = saves.length;
      await device.shop.close();
    }
    await device.restart();
  });
}
