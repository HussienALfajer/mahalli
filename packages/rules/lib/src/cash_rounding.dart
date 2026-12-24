import 'money.dart';

/// Which way cash is rounded. The name is what is stored.
enum RoundingDirection { nearest, up, down, off }

/// What is paid in cash for an amount: [due] + [difference] = [paid], always.
final class CashAmount {
  const CashAmount._(this.due, this.paid, this.difference);

  final Money due;
  final Money paid;

  /// A line of its own on an invoice and an entry of its own in the books (decision 0007, point 7).
  final Money difference;
}

/// How the shop rounds what is settled in cash in pounds (F-CSH-004). USD is not rounded.
///
/// The direction and the step are one value, because they are chosen, stored and synced together.
final class CashRounding {
  CashRounding(this.direction, this.step) {
    if (step <= 0) throw ArgumentError.value(step, 'step', 'A step is positive');
  }

  factory CashRounding.of(String key) {
    final match = RegExp(r'^([a-z]+):(\d+)$').firstMatch(key);
    final direction = RoundingDirection.values.where((direction) => direction.name == match?.group(1)).firstOrNull;
    if (match == null || direction == null) throw ArgumentError.value(key, 'key', 'Unknown rounding');
    return CashRounding(direction, int.parse(match.group(2)!));
  }

  /// The steps offered, in whole pounds: the notes that circulate.
  static const steps = [10, 25, 50, 100];

  final RoundingDirection direction;

  /// In whole pounds. It is kept while rounding is off, for the day it comes back.
  final int step;

  bool get isOff => direction == RoundingDirection.off;

  /// What is stored: `nearest:10`.
  String get key => '${direction.name}:$step';

  CashRounding copyWith({RoundingDirection? direction, int? step}) => CashRounding(direction ?? this.direction, step ?? this.step);

  /// An amount and its opposite give exact opposites, so a cancelled sale leaves nothing behind.
  CashAmount settle(Money due) {
    if (isOff || due.currency != Currency.syp) return CashAmount._(due, due, Money.zero(due.currency));
    final unit = BigInt.from(step) * due.currency.unit;
    final size = BigInt.from(due.minor).abs();
    final steps = switch (direction) {
      RoundingDirection.up => (size + unit - BigInt.one) ~/ unit,
      RoundingDirection.down => size ~/ unit,
      _ => divideHalfAwayFromZero(size, unit),
    };
    final paid = Money(fit(due.isNegative ? -steps * unit : steps * unit), due.currency);
    return CashAmount._(due, paid, paid - due);
  }

  @override
  bool operator ==(Object other) => other is CashRounding && other.direction == direction && other.step == step;

  @override
  int get hashCode => Object.hash(direction, step);

  @override
  String toString() => 'CashRounding($key)';
}
