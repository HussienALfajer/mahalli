import 'dart:async';

import 'package:mahalli_data/mahalli_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:test/test.dart';

import 'support/support.dart';

/// The exchange rate and the settings of the currency in the shop's database, below the interface (S-002).
void main() {
  // 10:42 in the shop.
  final morning = DateTime.utc(2026, 12, 24, 7, 42);

  group('recording a rate', () {
    test('AC-1, AC-2: both kinds in one save, the latest of each kind counts, and the history keeps all', () async {
      var time = morning;
      final (_, [device]) = await shopOn(1, now: () => time);
      final book = device.shop.currency;
      await device.rate(15750, official: 13450);
      var now = await book.watch().first;
      expect(now.rateInUse!.rate, rateOf(15750));
      expect(now.latest[RateKind.official]!.rate, rateOf(13450, RateKind.official));
      expect((now.rateInUse!.by, now.rateInUse!.at), ('أحمد', morning));
      expect(await device.operationsOf('exchange_rate.recorded'), 1);

      time = time.add(const Duration(hours: 1));
      await device.rate(16000);
      now = await book.watch().first;
      expect(now.rateInUse!.rate, rateOf(16000));
      expect(now.latest[RateKind.official]!.at, morning);
      expect(await device.history(), ['market 160.00 أحمد', 'market 157.50 أحمد', 'official 134.50 أحمد']);

      for (final change in ['UPDATE exchange_rates SET millionths = 1', 'DELETE FROM exchange_rates']) {
        await expectLater(device.shop.database.customStatement(change), throwsA(predicate((e) => '$e'.contains('insert-only'))));
      }
    });

    test('BR-1: what nobody could type is refused, whoever calls', () async {
      final (_, [device]) = await shopOn(1, now: () => morning);
      for (final rate in [
        ExchangeRate(Currency.syp, 157555555, RateKind.market),
        ExchangeRate(Currency.syp, 1000000010000, RateKind.market),
      ]) {
        await expectLater(
          device.shop.currency.record(by: device.person, rates: [rate]),
          throwsArgumentError,
          reason: '$rate',
        );
      }
      expect(await device.history(), isEmpty);
    });

    test('AC-25: rates and settings travel in a format that the version of S-001 knows to be newer than its own', () async {
      // Version 2 was the last one of S-001. It stops at a newer one and asks for an update (sync_test.dart); at an
      // unknown record in its own format it would report damage instead.
      final (_, [device]) = await shopOn(1, now: () => morning);
      await device.rate(15750);
      await device.shop.currency.showOldPounds(by: device.person, on: true);
      final formats = await device.rows(
        "SELECT format FROM operations WHERE body LIKE '%exchange_rate.recorded%' OR body LIKE '%currency.show_old_pounds%'",
      );
      expect([for (final row in formats) row['format']], [3, 3]);
    });

    test('AC-3: a rate in doubt is saved only when that doubt was accepted, also when another rate arrived meanwhile', () async {
      final (_, [device]) = await shopOn(1, now: () => morning);
      final book = device.shop.currency;
      Future<List<RateDoubt>> doubts(List<ExchangeRate> rates, {List<RateDoubt> accepted = const []}) async {
        try {
          await book.record(by: device.person, rates: rates, accepted: accepted);
          return const [];
        } on RatesInDoubt catch (refused) {
          return refused.doubts;
        }
      }

      final first = [rateOf(15750), rateOf(13450, RateKind.official)];
      final asked = await doubts(first);
      expect(asked, [isA<FirstOfItsKind>(), isA<FirstOfItsKind>()]);
      expect(await doubts(first, accepted: [asked.first]), hasLength(2), reason: 'half a yes is no yes');
      expect(await device.history(), isEmpty);
      expect(await doubts(first, accepted: asked), isEmpty);

      expect(await doubts([rateOf(17325)]), isEmpty);
      await device.rate(15750);
      final far = await doubts([rateOf(17326)]);
      expect(far.single, isA<FarFromLatest>());
      // Another rate arrives while the question stands on the screen.
      await device.rate(12000);
      final again = await doubts([rateOf(17326)], accepted: far);
      expect((again.single as FarFromLatest).latest, rateOf(12000));
      expect((await device.history()).first, 'market 120.00 أحمد');
    });

    test('what no form sends is refused too', () async {
      final (_, [device]) = await shopOn(1, now: () => morning);
      for (final rates in [
        <ExchangeRate>[],
        [rateOf(15750), rateOf(16000)],
        [rateOf(100000001)],
      ]) {
        await expectLater(
          device.shop.currency.record(by: device.person, rates: rates),
          throwsArgumentError,
          reason: '$rates',
        );
      }
    });

    test('AC-8: with a wrong clock nothing is recorded, and nothing after the clock was set right is lost', () async {
      var time = morning;
      final (_, [device]) = await shopOn(1, now: () => time);
      await device.rate(15750);
      time = morning.subtract(const Duration(days: 2));
      await expectLater(device.rate(16000), throwsA(isA<WrongClock>()));
      await expectLater(device.shop.currency.confirm(by: device.person), throwsA(isA<WrongClock>()));
      expect(await device.history(), hasLength(1));
      await device.shop.setRightTime(by: device.person, right: morning.add(const Duration(minutes: 1)));
      await device.rate(16000);
      expect((await device.history()).first, 'market 160.00 أحمد');
    });
  });

  group('AC-6: "the rate has not changed"', () {
    test('counts for one day of the shop, and only once however often it is pressed', () async {
      // 23:59 in the shop.
      var time = DateTime.utc(2026, 12, 23, 20, 59);
      final (_, [device]) = await shopOn(1, now: () => time);
      final book = device.shop.currency;
      expect(await book.confirm(by: device.person), isFalse, reason: 'there is no rate yet');
      await device.rate(15750);
      Future<bool> isOfToday() async => (await book.watch().first).rateInUse!.isOfToday(time, device.shop.zone);
      expect(await isOfToday(), isTrue);
      expect(await book.confirm(by: device.person), isFalse);

      time = time.add(const Duration(minutes: 1));
      expect(await isOfToday(), isFalse);
      expect(await Future.wait([for (var i = 0; i < 3; i += 1) book.confirm(by: device.person)]), [true, false, false]);
      expect(await isOfToday(), isTrue);
      expect(await device.history(), ['market 157.50 أحمد', 'market 157.50 أحمد']);
    });

    test('is about the kind in use: another kind of today changes nothing', () async {
      var time = morning;
      final (_, [device]) = await shopOn(1, now: () => time);
      await device.rate(15750);
      time = time.add(const Duration(days: 1));
      await device.shop.currency.record(
        by: device.person,
        rates: [rateOf(13450, RateKind.official)],
        accepted: [FirstOfItsKind(rateOf(13450, RateKind.official))],
      );
      expect(await device.shop.currency.confirm(by: device.person), isTrue);
      expect((await device.history()).first, 'market 157.50 أحمد');
    });

    test('a press after a rate of today arrived from elsewhere records nothing', () async {
      var time = morning;
      final (_, [first, second]) = await shopOn(2, now: () => time);
      await first.rate(15750);
      await first.shop.sync.run();
      await second.shop.sync.run();
      time = time.add(const Duration(days: 1));
      await first.rate(16000);
      await first.shop.sync.run();
      await second.shop.sync.run();
      expect(await second.shop.currency.confirm(by: second.person), isFalse);
      expect(await second.history(), hasLength(2));
    });

    test('a clock that was a day ahead leaves no rate that keeps the day open for ever', () async {
      var time = morning.add(const Duration(days: 1));
      final (_, [device]) = await shopOn(1, now: () => time);
      await device.rate(15750);
      time = morning;
      await device.shop.setRightTime(by: device.person, right: time);
      expect(await device.shop.currency.confirm(by: device.person), isTrue);
      final now = (await device.shop.currency.watch().first).rateInUse!;
      expect(now.isOfToday(time, device.shop.zone), isTrue);
      expect(await device.shop.currency.confirm(by: device.person), isFalse);
    });
  });

  test('AC-5: each role records and changes exactly what it may, and a refusal leaves no record', () async {
    var time = morning;
    final (_, [device]) = await shopOn(1, now: () => time);
    await device.rate(15750, official: 13450);
    final people = {
      device.person: (true, true),
      (await device.addStaff('منى', role: Role.branchManager)).$1: (true, false),
      (await device.addStaff('سامر')).$1: (false, false),
      (await device.addStaff('ليث', role: Role.technician)).$1: (false, false),
      (await device.addStaff('هدى', role: Role.accountant)).$1: (false, false),
      (await device.addStaff('رنا', switches: {Permission.changeExchangeRate: true})).$1: (true, false),
    };
    final gone = (await device.addStaff('عمر', switches: {Permission.changeExchangeRate: true})).$1;
    await device.shop.people.suspend(by: device.person, employee: gone.id);
    // What their screen was drawn with is out of date, and does not count.
    people[gone] = (false, false);
    final book = device.shop.currency;
    for (final MapEntry(key: person, value: (records, changes)) in people.entries) {
      time = time.add(const Duration(days: 1));
      final attempts = [
        (records, () => book.confirm(by: person)),
        (records, () => book.record(by: person, rates: [rateOf(15750)])),
        (changes, () => book.putInUse(by: person, kind: RateKind.official)),
        (changes, () => book.changeRounding(by: person, direction: RoundingDirection.up)),
        (changes, () => book.showOldPounds(by: person, on: true)),
        (changes, () => book.letCustomersSee(by: person, sees: CustomerSees.withUsd)),
      ];
      for (final (index, (isAllowed, attempt)) in attempts.indexed) {
        final before = await device.shop.recorder.highestNumber();
        if (isAllowed) {
          await attempt();
        } else {
          await expectLater(attempt(), throwsA(isA<NotAllowed>()), reason: '${person.role} $index');
        }
        expect(await device.shop.recorder.highestNumber() - before, isAllowed ? 1 : 0, reason: '${person.role} $index');
      }
    }
  });

  group('the settings', () {
    test('AC-10, AC-11, AC-12: a price keeps what made it, whatever is recorded or chosen later', () async {
      const device130 = UnitCost(130000000, Currency.usd);
      final (_, [device]) = await shopOn(1, now: () => morning);
      final book = device.shop.currency;
      expect((await book.watch().first).price(device130), isNull);

      await device.rate(15750);
      expect((await book.watch().first).price(const UnitCost(1250000, Currency.usd), quantity: 3)!.total, pounds(59064));
      final made = (await book.watch().first).price(device130)!;
      await expectLater(book.putInUse(by: device.person, kind: RateKind.official), throwsA(isA<NoRateYet>()));
      expect((await book.watch().first).inUse, RateKind.market);

      await device.rate(16000, official: 13450);
      expect((await book.watch().first).price(device130)!.total, pounds(2080000));
      await book.putInUse(by: device.person, kind: RateKind.official);
      await book.changeRounding(by: device.person, direction: RoundingDirection.up, step: 100);
      await book.letCustomersSee(by: device.person, sees: CustomerSees.withUsd);
      await book.showOldPounds(by: device.person, on: true);
      final now = await book.watch().first;
      expect((now.price(device130)!.total, now.price(device130)!.rate.kind), (pounds(1748500), RateKind.official));
      expect((made.total, made.rate), (pounds(2047500), rateOf(15750)));
      expect((made.reversal.total, made.reversal.rate), (pounds(-2047500), rateOf(15750)));
    });

    test('AC-11: only the other kind has a rate: there is no price, and the other kind is not taken instead', () async {
      final (_, [device]) = await shopOn(1, now: () => morning);
      final official = rateOf(13450, RateKind.official);
      await device.shop.currency.record(by: device.person, rates: [official], accepted: [FirstOfItsKind(official)]);
      final now = await device.shop.currency.watch().first;
      expect((now.rateInUse, now.price(const UnitCost(130000000, Currency.usd))), (null, null));
      expect(await device.shop.currency.confirm(by: device.person), isFalse);
    });

    test('AC-14, AC-15: first values, kept after a restart, and a step that outlives "no rounding"', () async {
      final (_, [device]) = await shopOn(1, now: () => morning);
      var now = await device.shop.currency.watch().first;
      expect((now.inUse, now.rounding.key, now.showsOldPounds), (RateKind.market, 'nearest:10', false));
      expect(now.customerSees, {device.person.branch: CustomerSees.poundsOnly});

      Future<String> round({RoundingDirection? direction, int? step}) async {
        await device.shop.currency.changeRounding(by: device.person, direction: direction, step: step);
        await device.restart();
        return (await device.shop.currency.watch().first).rounding.key;
      }

      expect(await round(step: 25), 'nearest:25');
      expect(await round(direction: RoundingDirection.off), 'off:25');
      expect(await round(direction: RoundingDirection.down), 'down:25');
      expect(() => round(step: 7), throwsArgumentError);
      await device.shop.currency.letCustomersSee(by: device.person, sees: CustomerSees.withUsd);
      await device.shop.currency.showOldPounds(by: device.person, on: true);
      await device.restart();
      now = await device.shop.currency.watch().first;
      expect((now.customerSeesIn(device.person.branch), now.showsOldPounds), (CustomerSees.withUsd, true));
    });

    test('choosing what is chosen already writes nothing', () async {
      final (_, [device]) = await shopOn(1, now: () => morning);
      await device.rate(15750);
      final before = await device.shop.recorder.highestNumber();
      final book = device.shop.currency;
      await book.putInUse(by: device.person, kind: RateKind.market);
      await book.changeRounding(by: device.person, direction: RoundingDirection.nearest, step: 10);
      await book.letCustomersSee(by: device.person, sees: CustomerSees.poundsOnly);
      await book.showOldPounds(by: device.person, on: false);
      expect(await device.shop.recorder.highestNumber(), before);
    });
  });

  test('AC-19: the audit log holds each event once, with who, where, before and after, and no refused attempt', () async {
    var time = morning;
    final (_, [device]) = await shopOn(1, now: () => time);
    final (manager, _) = await device.addStaff('منى', role: Role.branchManager);
    final book = device.shop.currency;
    await device.rate(15750, official: 13450);
    time = time.add(const Duration(days: 1));
    await book.confirm(by: manager);
    await expectLater(book.record(by: device.person, rates: [rateOf(99900)]), throwsA(isA<RatesInDoubt>()));
    await expectLater(book.putInUse(by: manager, kind: RateKind.official), throwsA(isA<NotAllowed>()));
    await book.putInUse(by: device.person, kind: RateKind.official);
    await book.changeRounding(by: device.person, direction: RoundingDirection.off);
    await book.letCustomersSee(by: device.person, sees: CustomerSees.withUsd);
    await book.showOldPounds(by: device.person, on: true);

    final log = await device.rows(
      'SELECT a.event, a.old_value, a.new_value, p.name, a.made_at, a.device = t.device AS here FROM audit_log a, this_device t '
      "LEFT JOIN employees p ON p.id = a.employee WHERE a.event LIKE 'exchange_rate.%' OR a.event LIKE 'currency.%' ORDER BY a.made, a.event",
    );
    expect(
      [for (final row in log) (row['event'], row['old_value'], row['new_value'], row['name'])],
      [
        ('exchange_rate.market', null, '157500000', 'أحمد'),
        ('exchange_rate.official', null, '134500000', 'أحمد'),
        ('exchange_rate.market', '157500000', '157500000', 'منى'),
        ('currency.rate_in_use', 'market', 'official', 'أحمد'),
        ('currency.cash_rounding', 'nearest:10', 'off:10', 'أحمد'),
        ('currency.customer_sees', 'syp', 'syp_and_usd', 'أحمد'),
        ('currency.show_old_pounds', '0', '1', 'أحمد'),
      ],
    );
    expect(log.every((row) => row['here'] == 1), isTrue);
    expect({for (final row in log) row['made_at']}, {morning.microsecondsSinceEpoch, time.microsecondsSinceEpoch});
  });

  group('AC-24: two devices without a connection', () {
    for (final order in ['the first', 'the second']) {
      test('the rate made last counts on both when $order syncs first, and both rates stay', () async {
        var time = morning;
        final (_, devices) = await shopOn(2, now: () => time);
        final [first, second] = devices;
        final (manager, _) = await first.addStaff('منى', role: Role.branchManager);
        await syncAll(devices);
        await first.rate(15800);
        time = time.add(const Duration(minutes: 5));
        await second.rate(15600, by: manager);
        time = time.add(const Duration(minutes: 5));
        await syncAll(order == 'the first' ? devices : [second, first]);
        for (final device in devices) {
          expect((await device.shop.currency.watch().first).rateInUse!.rate, rateOf(15600));
          expect(await device.history(), ['market 156.00 منى', 'market 158.00 أحمد']);
        }
      });

      test('a clock a day ahead counts from when the server received it, when $order syncs first', () async {
        var time = morning;
        final (_, devices) = await shopOn(2, now: () => time);
        final [ahead, right] = devices;
        ahead.now = () => time.add(const Duration(days: 1));
        // Started again without a connection, so that nothing tells it the time.
        await ahead.restart();
        await ahead.rate(15800);
        time = time.add(const Duration(minutes: 5));
        await right.rate(15600);
        time = time.add(const Duration(minutes: 5));
        final received = time;
        await syncAll(order == 'the first' ? devices : [right, ahead]);
        for (final device in devices) {
          final now = (await device.shop.currency.watch().first).rateInUse!;
          expect((now.rate, now.at), (rateOf(15800), received), reason: 'not in tomorrow');
          expect(await device.history(), hasLength(2));
        }

        // The next one corrects it, whichever device it comes from.
        time = time.add(const Duration(minutes: 5));
        final next = order == 'the first' ? right : ahead;
        await expectLater(ahead.rate(15900), throwsA(isA<WrongClock>()));
        ahead.now = () => time;
        await ahead.shop.setRightTime(by: ahead.person, right: time);
        await next.rate(15900);
        await syncAll(devices);
        for (final device in devices) {
          expect((await device.shop.currency.watch().first).rateInUse!.rate, rateOf(15900));
        }
      });

      test('the later rounding counts whole on both when $order syncs first', () async {
        var time = morning;
        final (_, devices) = await shopOn(2, now: () => time);
        final [first, second] = devices;
        await first.shop.currency.changeRounding(by: first.person, direction: RoundingDirection.up, step: 100);
        time = time.add(const Duration(minutes: 5));
        await second.shop.currency.changeRounding(by: second.person, step: 25);
        await syncAll(order == 'the first' ? devices : [second, first]);
        for (final device in devices) {
          expect((await device.shop.currency.watch().first).rounding.key, 'nearest:25');
        }
      });
    }

    test('AC-17: an amount typed in old pounds is the same new one on both', () async {
      final (_, devices) = await shopOn(2, now: () => morning);
      final [first, second] = devices;
      final amount = switch (readOldPounds('2,550,050')) {
        AmountRead(:final money) => money,
        AmountRefused() => throw StateError('not read'),
      };
      await first.shop.entries.issue(by: first.person, description: 'دين قديم', amount: amount);
      await syncAll(devices);
      for (final device in devices) {
        expect((await device.shop.entries.watch().first).single.amount, pounds(2550050));
      }
    });

    test('AC-16: the switch for old pounds and what a customer sees arrive on the other device', () async {
      final (_, devices) = await shopOn(2, now: () => morning);
      final [first, second] = devices;
      final arrival = second.shop.currency.watch().firstWhere((now) => now.showsOldPounds);
      await first.shop.currency.showOldPounds(by: first.person, on: true);
      await first.shop.currency.letCustomersSee(by: first.person, sees: CustomerSees.withUsd);
      await syncAll(devices);
      await arrival.timeout(const Duration(seconds: 10));
      expect((await second.shop.currency.watch().first).customerSeesIn(second.person.branch), CustomerSees.withUsd);
    });
  });
}

Money pounds(int minor) => Money(minor, Currency.syp);

Future<void> syncAll(List<TestDevice> devices) async {
  for (var round = 0; round < 2; round += 1) {
    for (final device in devices) {
      await device.shop.sync.run();
    }
  }
}

extension on TestDevice {
  /// Each rate with its kind and name, the newest first.
  Future<List<String>> history() async => [
    for (final recorded in await shop.currency.watchHistory().first)
      '${recorded.rate.kind.name} ${recorded.rate.ofOneDollar.minor ~/ 100}.${'${recorded.rate.ofOneDollar.minor % 100}'.padLeft(2, '0')} ${recorded.by}',
  ];

  Future<int> operationsOf(String kind) async => (await rows("SELECT 1 FROM operations WHERE body LIKE '{\"kind\":\"$kind\"%'")).length;
}
