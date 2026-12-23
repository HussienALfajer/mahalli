/// A currency the product keeps amounts in. The number of decimals is data (C-01), never a literal in a calculation.
final class Currency {
  const Currency._(this.code, this.decimals);

  /// ISO 4217 code.
  final String code;
  final int decimals;

  static const syp = Currency._('SYP', 2);
  static const usd = Currency._('USD', 2);
  static const all = [syp, usd];

  static Currency of(String code) =>
      all.firstWhere((currency) => currency.code == code, orElse: () => throw ArgumentError.value(code, 'code', 'Unknown currency'));

  /// How many of the smallest unit make one: 100 piastres in a pound.
  BigInt get unit => BigInt.from(10).pow(decimals);

  @override
  String toString() => code;
}

/// Two amounts of different currencies met where only one currency makes sense.
final class CurrencyMismatch implements Exception {
  const CurrencyMismatch(this.left, this.right);
  final Currency left;
  final Currency right;

  @override
  String toString() => 'CurrencyMismatch: $left and $right cannot be combined; convert first, with a rate';
}

/// A result does not fit in 64 bits. Dart would wrap around silently, so every calculation goes through [fit].
final class AmountOverflow implements Exception {
  const AmountOverflow(this.value);
  final BigInt value;

  @override
  String toString() => 'AmountOverflow: $value does not fit in 64 bits';
}

int fit(BigInt value) => value.isValidInt ? value.toInt() : throw AmountOverflow(value);

/// Divides and rounds half away from zero, the only rounding mode of the product (decision 0007).
///
/// An amount and its opposite therefore always round to exact opposites.
BigInt divideHalfAwayFromZero(BigInt numerator, BigInt denominator) {
  if (denominator <= BigInt.zero) throw ArgumentError.value(denominator, 'denominator', 'Must be positive');
  final quotient = (numerator.abs() * BigInt.two + denominator) ~/ (denominator * BigInt.two);
  return numerator.isNegative ? -quotient : quotient;
}

/// An exact amount: a whole number of the currency's smallest unit, together with the currency (decision 0007).
final class Money implements Comparable<Money> {
  const Money(this.minor, this.currency);
  const Money.zero(this.currency) : minor = 0;

  final int minor;
  final Currency currency;

  bool get isZero => minor == 0;
  bool get isNegative => minor < 0;

  /// Whether the amount has a part smaller than one whole unit.
  bool get hasFraction => BigInt.from(minor).remainder(currency.unit) != BigInt.zero;

  Money operator +(Money other) => Money(fit(BigInt.from(minor) + BigInt.from(_same(other).minor)), currency);
  Money operator -(Money other) => Money(fit(BigInt.from(minor) - BigInt.from(_same(other).minor)), currency);
  Money operator -() => Money(fit(-BigInt.from(minor)), currency);
  Money operator *(int quantity) => Money(fit(BigInt.from(minor) * BigInt.from(quantity)), currency);

  /// Shares this amount in proportion to [weights]. The shares always add up to the whole; the units left over by
  /// rounding down go to the largest remainders, and to the earlier share when two are equal.
  List<Money> split(List<int> weights) {
    if (weights.isEmpty || weights.any((weight) => weight < 0) || weights.every((weight) => weight == 0)) {
      throw ArgumentError.value(weights, 'weights', 'Needs at least one positive weight and no negative one');
    }
    final total = weights.fold(BigInt.zero, (sum, weight) => sum + BigInt.from(weight));
    final whole = BigInt.from(minor).abs();
    final shares = <BigInt>[];
    final remainders = <BigInt>[];
    for (final weight in weights) {
      final exact = whole * BigInt.from(weight);
      shares.add(exact ~/ total);
      remainders.add(exact.remainder(total));
    }
    final left = (whole - shares.fold(BigInt.zero, (sum, share) => sum + share)).toInt();
    final order = List.generate(weights.length, (index) => index)
      ..sort((a, b) {
        final byRemainder = remainders[b].compareTo(remainders[a]);
        return byRemainder != 0 ? byRemainder : a.compareTo(b);
      });
    for (final index in order.take(left)) {
      shares[index] += BigInt.one;
    }
    return [for (final share in shares) Money(fit(isNegative ? -share : share), currency)];
  }

  Money _same(Money other) => other.currency == currency ? other : throw CurrencyMismatch(currency, other.currency);

  @override
  int compareTo(Money other) => minor.compareTo(_same(other).minor);

  @override
  bool operator ==(Object other) => other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);

  @override
  String toString() => 'Money($minor, $currency)';
}
