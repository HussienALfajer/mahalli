import 'dart:math';

import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:test/test.dart';

import 'money_test.dart' show anyAmount;
import 'numbers_test.dart' show arabic, seen, western;

/// The exchange rate and the currency engine of spec S-002, with the numbers the owner confirmed on 2026-12-24.
void main() {
  Money syp(int minor) => Money(minor, Currency.syp);
  ExchangeRate rate(int piastres, [RateKind kind = RateKind.market]) => ExchangeRate(Currency.syp, piastres * 10000, kind);
  const device = UnitCost(130000000, Currency.usd);
  const protector = UnitCost(1250000, Currency.usd);

  group('a typed rate', () {
    RateProblem? problem(String typed) => switch (readRate(typed, RateKind.market)) {
      RateRefused(:final problem) => problem,
      RateRead() => null,
    };
    ExchangeRate? read(String typed) => switch (readRate(typed, RateKind.official)) {
      RateRead(:final rate) => rate,
      RateRefused() => null,
    };

    test('AC-4: is refused with its own reason', () {
      expect(problem(''), RateProblem.empty);
      expect(problem('0'), RateProblem.zero);
      expect(problem('0.00'), RateProblem.zero);
      expect(problem('1,000,000.01'), RateProblem.tooLarge);
      expect(problem('9' * 30), RateProblem.tooLarge);
      expect(problem('157.5555'), RateProblem.tooManyDecimals);
      for (final typed in ['157.555', '1.500', '1,5']) {
        expect(problem(typed), RateProblem.ambiguous, reason: typed);
      }
      for (final typed in ['abc', '-5', '157ل']) {
        expect(problem(typed), RateProblem.notANumber, reason: typed);
      }
    });

    test('AC-4: is read in both digit sets, up to a million', () {
      expect(read('157.5'), rate(15750, RateKind.official));
      expect(read('١٥٧٫٥٠'), rate(15750, RateKind.official));
      expect(read('1,000,000'), rate(100000000, RateKind.official));
      expect(read('0.01'), rate(1, RateKind.official));
    });
  });

  group('AC-3: the question before a rate is saved', () {
    test('comes above a tenth in both directions, and not at a tenth', () {
      final latest = rate(15750);
      for (final (typed, asks) in [(17325, false), (14175, false), (17326, true), (14174, true), (15750, false)]) {
        expect(doubtAbout(rate(typed), latest: latest) != null, asks, reason: '$typed');
      }
    });

    test('names how far it is, and the new pounds of a rate typed in old ones', () {
      final old = doubtAbout(rate(1575000), latest: rate(15750))! as FarFromLatest;
      expect((old.percent, old.isHigher, old.inNewPounds), (9900, true, syp(15750)));
      expect(seen(western.percent(old.percent)), '9,900%');
      final lower = doubtAbout(rate(12000), latest: rate(15750))! as FarFromLatest;
      expect((lower.percent, lower.isHigher, lower.inNewPounds), (24, false, null));
      // A hundredth of it is a tenth away from the latest, and no more.
      expect((doubtAbout(rate(1732500), latest: rate(15750))! as FarFromLatest).inNewPounds, syp(17325));
      expect((doubtAbout(rate(1732501), latest: rate(15750))! as FarFromLatest).inNewPounds, isNull);
    });

    test('comes for the first rate of its kind', () => expect(doubtAbout(rate(15750), latest: null), isA<FirstOfItsKind>()));
  });

  group('from USD to pounds', () {
    test('AC-9: the worked prices, each with its original, its rate and its type', () {
      for (final (base, quantity, total) in [(device, 1, 2047500), (protector, 1, 19688), (protector, 3, 59064)]) {
        final line = priceLine(base, inUse: rate(15750), quantity: quantity)!;
        expect(line.total, syp(total));
        expect((line.base, line.quantity), (base, quantity));
        expect(line.rate, rate(15750));
        expect(line.rate.kind, RateKind.market);
      }
    });

    test('AC-9: a price that does not fit is refused, never wrapped around', () {
      const huge = UnitCost(0x7FFFFFFFFFFFFFFF, Currency.usd);
      expect(() => priceLine(huge, inUse: rate(100000000)), throwsA(isA<AmountOverflow>()));
      expect(() => priceLine(huge, inUse: rate(15750), quantity: 1 << 40), throwsA(isA<AmountOverflow>()));
    });

    test('AC-10: a reversal copies the amounts with the opposite sign', () {
      final reversal = priceLine(device, inUse: rate(15750))!.reversal;
      expect((reversal.total, reversal.rate, reversal.base), (syp(-2047500), rate(15750), device));
      expect(reversal.unitPrice * reversal.quantity, reversal.total);
    });

    test('AC-11: without a rate in use there is no price', () => expect(priceLine(device, inUse: null), isNull));
  });

  group('AC-13: cash rounding', () {
    final first = CashRounding(RoundingDirection.nearest, 10);

    test('every cell of the table of BR-15, and off', () {
      const due = Money(2106564, Currency.syp);
      final table = {
        10: [(2107000, 436), (2107000, 436), (2106000, -564)],
        25: [(2107500, 936), (2107500, 936), (2105000, -1564)],
        50: [(2105000, -1564), (2110000, 3436), (2105000, -1564)],
        100: [(2110000, 3436), (2110000, 3436), (2100000, -6564)],
      };
      expect(table.keys, CashRounding.steps);
      for (final MapEntry(key: step, value: cells) in table.entries) {
        for (final (index, direction) in [RoundingDirection.nearest, RoundingDirection.up, RoundingDirection.down].indexed) {
          final cash = CashRounding(direction, step).settle(due);
          expect((cash.paid.minor, cash.difference.minor), cells[index], reason: '$direction $step');
        }
        final off = CashRounding(RoundingDirection.off, step).settle(due);
        expect((off.paid, off.difference), (due, syp(0)));
      }
    });

    test('exactly half goes up, a few pounds go to nothing, and USD is left alone', () {
      expect(first.settle(syp(157500)).paid, syp(158000));
      expect(first.settle(syp(499)).paid, syp(0));
      expect(first.settle(const Money(1234, Currency.usd)).paid, const Money(1234, Currency.usd));
    });

    test('100,000 random amounts with every setting: nothing is lost, and an amount and its reversal cancel', () {
      final random = Random(23);
      for (var run = 0; run < 100000; run += 1) {
        final due = syp(anyAmount(random, bits: 60));
        for (final direction in RoundingDirection.values) {
          for (final step in CashRounding.steps) {
            final rounding = CashRounding(direction, step);
            final cash = rounding.settle(due);
            final back = rounding.settle(-due);
            final isWhole = rounding.isOff || cash.paid.minor.remainder(step * 100) == 0;
            final isNear = cash.difference.minor.abs() < step * 100;
            if (due + cash.difference != cash.paid ||
                !isWhole ||
                !isNear ||
                back.paid != -cash.paid ||
                back.difference != -cash.difference) {
              fail('$rounding of $due: ${cash.paid}, ${cash.difference}; reversed: ${back.paid}, ${back.difference}');
            }
          }
        }
      }
    });

    test('is stored as one text and read back', () {
      for (final direction in RoundingDirection.values) {
        final rounding = CashRounding(direction, 25);
        expect(CashRounding.of(rounding.key), rounding);
      }
      expect(first.key, 'nearest:10');
      for (final broken in ['', 'nearest', 'sideways:10', 'up:0', 'up:-5']) {
        expect(() => CashRounding.of(broken), throwsArgumentError, reason: broken);
      }
    });
  });

  group('AC-15: what a customer reads', () {
    String write(int minor, List<ExchangeRate?> rates, {CustomerSees sees = CustomerSees.withUsd}) =>
        seen(western.forCustomer(syp(minor), rates: rates, sees: sees));

    test('pounds only, whatever rate is kept', () => expect(write(1575000, [rate(15750)], sees: CustomerSees.poundsOnly), '15,750 ل.س'));

    test('the equivalent in USD beside an amount that one rate made', () {
      expect(write(1575000, [rate(15750)]), r'15,750 ل.س (100 $)');
      expect(write(19688, [rate(15750)]), r'196.88 ل.س (1.25 $)');
      expect(write(3150000, [rate(15750), rate(15750)]), r'31,500 ل.س (200 $)');
      expect(seen(arabic.forCustomer(syp(19688), rates: [rate(15750)], sees: CustomerSees.withUsd)), r'١٩٦٫٨٨ ل.س (١٫٢٥ $)');
    });

    test('pounds only beside a fixed price, two rates, two types, or a fixed price among others', () {
      for (final rates in <List<ExchangeRate?>>[
        [null],
        [],
        [rate(15750), rate(16000)],
        [rate(15750), rate(15750, RateKind.official)],
        [rate(15750), null],
      ]) {
        expect(write(1575000, rates), '15,750 ل.س', reason: '$rates');
      }
    });

    test('an amount that is not in pounds is never written for a customer', () {
      expect(
        () => western.forCustomer(const Money(100, Currency.usd), rates: [rate(15750)], sees: CustomerSees.withUsd),
        throwsA(isA<CurrencyMismatch>()),
      );
    });

    test('the choice is stored under a permanent name', () {
      expect([for (final sees in CustomerSees.values) sees.key], ['syp', 'syp_and_usd']);
      expect(CustomerSees.of('syp'), CustomerSees.poundsOnly);
      expect(() => CustomerSees.of('usd'), throwsArgumentError);
    });
  });

  group('old pounds', () {
    AmountProblem? problem(String typed) => switch (readOldPounds(typed)) {
      AmountRefused(:final problem) => problem,
      AmountRead() => null,
    };

    test('AC-17: 2,550,050 old pounds are 25,500.50 new ones, and decimals are refused', () {
      expect((readOldPounds('2,550,050') as AmountRead).money, syp(2550050));
      expect(seen(western.amountDigits(syp(2550050))), '25,500.50');
      expect(problem('255.5'), AmountProblem.tooManyDecimals);
      expect(problem('255.50'), AmountProblem.tooManyDecimals);
      expect(problem('١٥٧٫٥'), AmountProblem.tooManyDecimals);
      expect(problem('1.500'), AmountProblem.ambiguous);
      expect(problem(''), AmountProblem.empty);
      expect(problem('9' * 30), AmountProblem.tooLarge);
    });

    test('AC-18: 100,000 random old amounts come back as they were typed', () {
      final random = Random(29);
      for (var run = 0; run < 100000; run += 1) {
        final old = anyAmount(random).abs();
        final money = (readOldPounds('$old') as AmountRead).money;
        final hundredfold = BigInt.from(money.minor) * BigInt.from(100);
        if (hundredfold != BigInt.from(old) * Currency.syp.unit || inOldPounds(money) != old) fail('$old became $money');
      }
    });

    test('AC-16: a USD amount has no equivalent in old pounds', () {
      expect(inOldPounds(rate(15750).ofOneDollar), 15750);
      expect(() => inOldPounds(const Money(100, Currency.usd)), throwsA(isA<CurrencyMismatch>()));
    });
  });

  test('a rate, a percentage and a difference are written whole, in both digit sets', () {
    expect(seen(western.rate(rate(16000))), '160.00');
    expect(seen(arabic.rate(rate(15750))), '١٥٧٫٥٠');
    expect(seen(arabic.percent(9900)), '٩٬٩٠٠%');
    expect(seen(western.amountDigits(syp(436), signed: true)), '+4.36');
    expect(seen(western.amountDigits(syp(-564), signed: true)), '-5.64');
    expect(seen(western.amountDigits(syp(0), signed: true)), '0');
    for (final writer in [western, arabic]) {
      for (final value in [writer.rate(rate(15750)), writer.percent(10), writer.amountDigits(syp(436), signed: true)]) {
        expect(value, matches(RegExp('^\u2066[^\u2066-\u2069]*\u2069\$')));
      }
    }
  });

  test('AC-5: who may record a rate, see the rates and change the settings', () {
    (bool, bool, bool) rights(Role role, [Set<Permission>? permissions]) {
      final rights = CurrencyRights(role, permissions ?? usualPermissions(role));
      return (rights.recordsRates, rights.seesRates, rights.changesSettings);
    }

    expect(rights(Role.owner), (true, true, true));
    expect(rights(Role.branchManager), (true, true, false));
    expect(rights(Role.accountant), (false, true, false));
    expect(rights(Role.seller), (false, false, false));
    expect(rights(Role.technician), (false, false, false));
    expect(rights(Role.seller, {Permission.changeExchangeRate}), (true, true, false));
  });
}
