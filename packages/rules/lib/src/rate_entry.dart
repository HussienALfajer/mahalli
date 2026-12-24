import 'money.dart';
import 'number_reader.dart';
import 'rates.dart';
import 'staff.dart';

/// The largest rate that is accepted, in units for 1 USD (S-002, BR-1).
const largestRate = 1000000;

/// Why a typed rate was not accepted.
enum RateProblem { empty, notANumber, ambiguous, tooManyDecimals, zero, tooLarge }

sealed class RateReading {
  const RateReading();
}

final class RateRead extends RateReading {
  const RateRead(this.rate);
  final ExchangeRate rate;
}

final class RateRefused extends RateReading {
  const RateRefused(this.problem);
  final RateProblem problem;
}

/// Reads a typed rate by the rules of a typed amount, because a rate is what 1 USD costs.
RateReading readRate(String typed, RateKind kind, {Currency currency = Currency.syp}) {
  switch (readAmount(typed, currency)) {
    case AmountRefused(:final problem):
      return RateRefused(switch (problem) {
        AmountProblem.empty => RateProblem.empty,
        AmountProblem.notANumber => RateProblem.notANumber,
        AmountProblem.ambiguous => RateProblem.ambiguous,
        AmountProblem.tooManyDecimals => RateProblem.tooManyDecimals,
        AmountProblem.tooLarge => RateProblem.tooLarge,
      });
    case AmountRead(:final money):
      if (money.isZero) return const RateRefused(RateProblem.zero);
      final minor = BigInt.from(money.minor);
      if (minor > BigInt.from(largestRate) * currency.unit) return const RateRefused(RateProblem.tooLarge);
      return RateRead(ExchangeRate(currency, fit(minor * millionth ~/ currency.unit), kind));
  }
}

/// A rate that is saved only after a question (S-002, BR-7).
sealed class RateDoubt {
  const RateDoubt(this.entered);
  final ExchangeRate entered;
}

/// Nothing to compare it with.
final class FirstOfItsKind extends RateDoubt {
  const FirstOfItsKind(super.entered);

  @override
  bool operator ==(Object other) => other is FirstOfItsKind && other.entered == entered;

  @override
  int get hashCode => entered.hashCode;
}

/// More than a tenth away from the latest of its kind.
final class FarFromLatest extends RateDoubt {
  const FarFromLatest(super.entered, {required this.latest, required this.percent, required this.inNewPounds});

  final ExchangeRate latest;

  /// How far, in whole percent of the latest, without a sign.
  final int percent;

  /// What it is in new pounds when it looks typed in old ones, otherwise null.
  final Money? inNewPounds;

  bool get isHigher => entered.millionths > latest.millionths;

  /// The rest follows from these two.
  @override
  bool operator ==(Object other) => other is FarFromLatest && other.entered == entered && other.latest == latest;

  @override
  int get hashCode => Object.hash(entered, latest);
}

/// Null: it is saved at once.
RateDoubt? doubtAbout(ExchangeRate entered, {required ExchangeRate? latest}) {
  if (latest == null) return FirstOfItsKind(entered);
  final now = BigInt.from(entered.millionths);
  final before = BigInt.from(latest.millionths);
  if (!_isFar(now, before)) return null;
  final oldPounds = BigInt.from(100);
  return FarFromLatest(
    entered,
    latest: latest,
    percent: fit(divideHalfAwayFromZero((now - before).abs() * BigInt.from(100), before)),
    inNewPounds: _isFar(now, before * oldPounds)
        ? null
        : Money(fit(divideHalfAwayFromZero(now * entered.currency.unit, millionth * oldPounds)), entered.currency),
  );
}

/// More than a tenth away. Exactly a tenth is not.
bool _isFar(BigInt value, BigInt from) => (value - from).abs() * BigInt.from(10) > from;

/// What somebody may do with the currencies of the shop (S-002, BR-8). The same answers draw the screens and guard the
/// save.
final class CurrencyRights {
  const CurrencyRights(this.role, this.permissions);

  final Role role;
  final Set<Permission> permissions;

  bool get recordsRates => role == Role.owner || permissions.contains(Permission.changeExchangeRate);
  bool get seesRates => recordsRates || permissions.contains(Permission.seeCost);
  bool get changesSettings => role == Role.owner;
}
