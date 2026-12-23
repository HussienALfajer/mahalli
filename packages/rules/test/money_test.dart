import 'dart:math';

import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:test/test.dart';

/// A whole number of up to [bits] bits, either sign, with small numbers as likely as huge ones.
int anyAmount(Random random, {int bits = 62}) {
  final size = 1 + random.nextInt(bits);
  var value = BigInt.zero;
  for (var i = 0; i < size; i += 1) {
    value = (value << 1) | BigInt.from(random.nextInt(2));
  }
  return random.nextBool() ? value.toInt() : -value.toInt();
}

/// Whether [rounded] is numerator / denominator rounded half away from zero, checked without dividing.
bool isRoundedRight(BigInt numerator, BigInt denominator, BigInt rounded) {
  final error = (numerator.abs() - rounded.abs() * denominator) * BigInt.two;
  final sameSide = rounded == BigInt.zero || rounded.isNegative == numerator.isNegative;
  return sameSide && error < denominator && error >= -denominator;
}

void main() {
  test('amounts of different currencies are never added, subtracted or compared', () {
    const syp = Money(100, Currency.syp);
    const usd = Money(100, Currency.usd);
    expect(() => syp + usd, throwsA(isA<CurrencyMismatch>()));
    expect(() => syp - usd, throwsA(isA<CurrencyMismatch>()));
    expect(() => syp.compareTo(usd), throwsA(isA<CurrencyMismatch>()));
    expect(syp == usd, isFalse);
  });

  test('a result beyond 64 bits is an error, not a wrong number', () {
    const largest = Money(0x7FFFFFFFFFFFFFFF, Currency.syp);
    expect(() => largest + const Money(1, Currency.syp), throwsA(isA<AmountOverflow>()));
    expect(() => largest * 2, throwsA(isA<AmountOverflow>()));
    expect(() => -const Money(-0x8000000000000000, Currency.syp), throwsA(isA<AmountOverflow>()));
    final rate = ExchangeRate(Currency.syp, 157500000, RateKind.market);
    expect(() => convert(const Money(0x7FFFFFFFFFFFFFFF, Currency.usd), rate), throwsA(isA<AmountOverflow>()));
  });

  test('shares always add up to the whole, and equal shares differ by one unit at most', () {
    final random = Random(7);
    for (var run = 0; run < 20000; run += 1) {
      final whole = Money(anyAmount(random), Currency.syp);
      final equal = whole.split(List.filled(1 + random.nextInt(36), 1));
      expect(equal.reduce((a, b) => a + b), whole);
      final sizes = [for (final share in equal) share.minor];
      expect(sizes.reduce(max) - sizes.reduce(min), lessThanOrEqualTo(1));

      final weights = [1, for (var i = 0; i <= random.nextInt(12); i += 1) random.nextInt(100000)];
      expect(whole.split(weights).reduce((a, b) => a + b), whole);
    }
  });

  test('the leftover units of a split go to the largest remainders', () {
    expect(
      [
        for (final share in const Money(100, Currency.syp).split([1, 1, 1])) share.minor,
      ],
      [34, 33, 33],
    );
    expect(
      [
        for (final share in const Money(-100, Currency.syp).split([1, 1, 1])) share.minor,
      ],
      [-34, -33, -33],
    );
    expect(
      [
        for (final share in const Money(10, Currency.syp).split([0, 3, 1])) share.minor,
      ],
      [0, 8, 2],
    );
    expect(() => const Money(10, Currency.syp).split([0, 0]), throwsArgumentError);
  });

  test('conversion agrees with an independent exact check, in both directions and at any size', () {
    final random = Random(11);
    for (var run = 0; run < 50000; run += 1) {
      final rate = ExchangeRate(Currency.syp, 1 + random.nextInt(1 << 32), RateKind.values[random.nextInt(2)]);
      final perUsd = BigInt.from(rate.millionths);
      final toSyp = Money(anyAmount(random, bits: 44), Currency.usd);
      final syp = convert(toSyp, rate);
      expect(isRoundedRight(BigInt.from(toSyp.minor) * perUsd, millionth, BigInt.from(syp.amount.minor)), isTrue);
      expect(syp.amount.currency, Currency.syp);
      expect(syp.original, toSyp);
      expect(syp.rate, same(rate));

      final toUsd = Money(anyAmount(random, bits: 40), Currency.syp);
      final usd = convert(toUsd, rate).amount;
      expect(isRoundedRight(BigInt.from(toUsd.minor) * millionth, perUsd, BigInt.from(usd.minor)), isTrue);
    }
  });

  test('an amount and its reversal convert to exact opposites', () {
    final random = Random(13);
    for (var run = 0; run < 20000; run += 1) {
      final rate = ExchangeRate(Currency.syp, 1 + random.nextInt(1 << 30), RateKind.official);
      final original = Money(anyAmount(random, bits: 44), Currency.usd);
      expect(convert(-original, rate).amount, -convert(original, rate).amount);
    }
  });

  test('the worked example of the rate: 100 USD at 157.5 is 15,750 SYP', () {
    final rate = ExchangeRate(Currency.syp, 157500000, RateKind.market);
    expect(convert(const Money(10000, Currency.usd), rate).amount, const Money(1575000, Currency.syp));
  });

  test('a cheap lot keeps its value: 1,000 pieces for 5 USD, and 12 pieces for 10 USD', () {
    expect(UnitCost.ofLot(const Money(500, Currency.usd), 1000).forQuantity(1000), const Money(500, Currency.usd));
    expect(UnitCost.ofLot(const Money(1000, Currency.usd), 12).forQuantity(12), const Money(1000, Currency.usd));
  });

  test('a price in pounds is rounded once, before it is multiplied', () {
    final rate = ExchangeRate(Currency.syp, 157500000, RateKind.market);
    final price = const UnitCost(350000, Currency.usd).priceAt(rate);
    expect(price, const Money(5513, Currency.syp));
    expect(price * 7, const Money(38591, Currency.syp));
  });
}
