import 'money.dart';

/// Why a typed amount was not accepted. The interface turns each one into a sentence that says what to do.
enum AmountProblem { empty, notANumber, ambiguous, tooManyDecimals, tooLarge }

sealed class AmountReading {
  const AmountReading();
}

final class AmountRead extends AmountReading {
  const AmountRead(this.money);
  final Money money;
}

final class AmountRefused extends AmountReading {
  const AmountRefused(this.problem);
  final AmountProblem problem;
}

/// Turns Arabic-Indic and Persian digits into Western ones and drops invisible direction marks. Everything else stays.
String westernDigits(String text) {
  final out = StringBuffer();
  for (final rune in text.runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      out.writeCharCode(rune - 0x0660 + 0x30);
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      out.writeCharCode(rune - 0x06F0 + 0x30);
    } else if (!_directionMarks.contains(rune)) {
      out.writeCharCode(rune);
    }
  }
  return out.toString();
}

const _directionMarks = {0x061C, 0x200E, 0x200F, 0x202A, 0x202B, 0x202C, 0x202D, 0x202E, 0x2066, 0x2067, 0x2068, 0x2069};

/// The one function that reads a typed amount (decision 0012).
///
/// It accepts both digit sets and both decimal marks, and a comma only as a thousands mark in the right place.
/// What can be read two ways (`1,5` or `1.500`) is refused and never guessed.
AmountReading readAmount(String typed, Currency currency) => _read(typed, currency, decimals: currency.decimals);

/// Reads an amount typed in old Syrian pounds and gives it in new ones, exactly: 100 old pounds are 1 new pound (C-01), so
/// one old pound is one new piastre. Old pounds are whole numbers.
AmountReading readOldPounds(String typed) => _read(typed, Currency.syp, decimals: 0);

/// What an amount in new pounds was in old ones.
int inOldPounds(Money money) => money.currency == Currency.syp ? money.minor : throw CurrencyMismatch(money.currency, Currency.syp);

/// [decimals] is how many may be typed. Without the mark, the digits typed count the smallest unit of [currency].
AmountReading _read(String typed, Currency currency, {required int decimals}) {
  final text = westernDigits(typed).trim();
  if (text.isEmpty) return const AmountRefused(AmountProblem.empty);
  if (!RegExp('^[0-9.,\u066B\u066C]+\$').hasMatch(text) || !text.contains(RegExp('[0-9]'))) {
    return const AmountRefused(AmountProblem.notANumber);
  }

  final match = RegExp('^([0-9]+|[1-9][0-9]{0,2}(?:[,\u066C][0-9]{3})+)(?:([.\u066B])([0-9]+))?\$').firstMatch(text);
  if (match == null) return const AmountRefused(AmountProblem.ambiguous);
  final whole = match.group(1)!.replaceAll(RegExp('[,\u066C]'), '');
  final fraction = match.group(3) ?? '';
  if (fraction.length > decimals) {
    // `1.500` is fifteen hundred to one person and one and a half to another. The Arabic mark has one meaning only.
    final twoReadings = match.group(2) == '.' && fraction.length == 3 && !match.group(1)!.contains(RegExp('[,\u066C]'));
    return AmountRefused(twoReadings ? AmountProblem.ambiguous : AmountProblem.tooManyDecimals);
  }

  final minor = BigInt.parse(whole + fraction.padRight(decimals, '0'));
  if (!minor.isValidInt) return const AmountRefused(AmountProblem.tooLarge);
  return AmountRead(Money(minor.toInt(), currency));
}
