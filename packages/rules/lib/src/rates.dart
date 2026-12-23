import 'money.dart';

/// Unit costs, base prices and rates are whole numbers of millionths (decision 0007).
final millionth = BigInt.from(1000000);

/// The two rates the owner's table keeps (C-02).
enum RateKind { official, market }

/// How many units of [currency] equal 1 USD. Every currency is quoted against USD, so two rates never contradict a third.
final class ExchangeRate {
  ExchangeRate(this.currency, this.millionths, this.kind) {
    if (currency == Currency.usd) throw ArgumentError.value(currency, 'currency', 'USD is the base and has no rate');
    if (millionths <= 0) throw ArgumentError.value(millionths, 'millionths', 'A rate is positive');
  }

  final Currency currency;
  final int millionths;
  final RateKind kind;

  @override
  String toString() => 'ExchangeRate($millionths millionths of $currency for 1 USD, ${kind.name})';
}

/// What a conversion returns: the result never travels without the rate that made it.
final class Converted {
  const Converted(this.original, this.amount, this.rate);
  final Money original;
  final Money amount;
  final ExchangeRate rate;
}

/// The only place an amount changes its currency. Intermediate numbers have any size; the result is rounded once.
Converted convert(Money original, ExchangeRate rate) {
  final quoted = rate.currency;
  final units = BigInt.from(original.minor);
  final perUsd = BigInt.from(rate.millionths);
  if (original.currency == Currency.usd) {
    final minor = divideHalfAwayFromZero(units * perUsd * quoted.unit, Currency.usd.unit * millionth);
    return Converted(original, Money(fit(minor), quoted), rate);
  }
  if (original.currency == quoted) {
    final minor = divideHalfAwayFromZero(units * millionth * Currency.usd.unit, quoted.unit * perUsd);
    return Converted(original, Money(fit(minor), Currency.usd), rate);
  }
  throw CurrencyMismatch(original.currency, quoted);
}

/// The cost or base price of one piece, precise enough for a lot of 1,000 pieces bought for 5 USD.
final class UnitCost {
  const UnitCost(this.millionths, this.currency);

  /// The cost of one piece of a lot, rounded once to a millionth.
  factory UnitCost.ofLot(Money total, int pieces) {
    if (pieces <= 0) throw ArgumentError.value(pieces, 'pieces', 'A lot has at least one piece');
    final exact = divideHalfAwayFromZero(BigInt.from(total.minor) * millionth, total.currency.unit * BigInt.from(pieces));
    return UnitCost(fit(exact), total.currency);
  }

  final int millionths;
  final Currency currency;

  /// Cost of a line: unit cost × quantity, rounded once to the currency's smallest unit.
  Money forQuantity(int quantity) {
    final exact = BigInt.from(millionths) * BigInt.from(quantity) * currency.unit;
    return Money(fit(divideHalfAwayFromZero(exact, millionth)), currency);
  }

  /// The price of one piece in the rate's currency, converted and rounded once, before it is multiplied by a quantity.
  Money priceAt(ExchangeRate rate) {
    if (currency != Currency.usd) throw CurrencyMismatch(currency, Currency.usd);
    final exact = BigInt.from(millionths) * BigInt.from(rate.millionths) * rate.currency.unit;
    return Money(fit(divideHalfAwayFromZero(exact, millionth * millionth)), rate.currency);
  }

  @override
  String toString() => 'UnitCost($millionths millionths of $currency)';
}
