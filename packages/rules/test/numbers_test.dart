import 'dart:math';

import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:test/test.dart';

const words = ValueWords(
  currencySymbols: {'SYP': 'ل.س', 'USD': r'$'},
  months: ['ك٢', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران', 'تموز', 'آب', 'أيلول', 'ت١', 'ت٢', 'كانون الأول'],
);
const western = ValueWriter(words);
const arabic = ValueWriter(words, digits: DigitSet.arabicIndic);

/// The text a person sees: without the invisible isolates.
String seen(String text) => text.replaceAll(RegExp('[\u2066-\u2069]'), '').replaceAll('\u00A0', ' ');

String inSet(String text, int zero) => String.fromCharCodes([
  for (final unit in text.codeUnits) unit >= 0x30 && unit <= 0x39 ? unit - 0x30 + zero : unit,
]);

void main() {
  group('writing', () {
    test('amounts', () {
      expect(seen(western.amount(const Money(2551000, Currency.syp))), '25,510 ل.س');
      expect(seen(western.amount(const Money(2425526, Currency.syp))), '24,255.26 ل.س');
      expect(seen(western.amount(const Money(30000, Currency.usd))), r'300 $');
      expect(seen(western.amount(const Money(-50005, Currency.syp))), '-500.05 ل.س');
      expect(seen(western.amount(const Money(-5, Currency.syp))), '-0.05 ل.س');
      expect(seen(western.amount(const Money(100, Currency.syp), decimals: true)), '1.00 ل.س');
      expect(seen(arabic.amount(const Money(2425526, Currency.syp))), '٢٤٬٢٥٥٫٢٦ ل.س');
      expect(seen(western.amountDigits(const Money(2425526, Currency.syp), grouped: false)), '24255.26');
    });

    test('a column shows decimals for all its amounts or for none', () {
      expect(ValueWriter.columnNeedsDecimals(const [Money(100, Currency.syp), Money(200, Currency.syp)]), isFalse);
      expect(ValueWriter.columnNeedsDecimals(const [Money(100, Currency.syp), Money(250, Currency.syp)]), isTrue);
    });

    test('dates and times use the shop\'s day, whatever the device\'s zone is', () {
      const zone = ShopTimeZone.damascus;
      final lateEvening = DateTime.utc(2026, 12, 23, 21, 30);
      expect(zone.dateOf(lateEvening), const BusinessDate(2026, 12, 24));
      expect(zone.dateOf(lateEvening.toLocal()), const BusinessDate(2026, 12, 24));
      expect(seen(western.date(zone.dateOf(lateEvening))), '24/12/2026');
      expect(seen(western.longDate(const BusinessDate(2026, 12, 3))), '3 كانون الأول 2026');
      expect(seen(western.time(lateEvening, zone)), '00:30');
      expect(BusinessDate.parse('2026-12-24'), const BusinessDate(2026, 12, 24));
      expect(() => BusinessDate.parse('2026-02-30'), throwsFormatException);
    });

    test('every value is isolated, and an identifier is always Western', () {
      for (final writer in [western, arabic]) {
        final values = [
          writer.amount(const Money(1, Currency.syp)),
          writer.amountDigits(const Money(1, Currency.syp)),
          writer.count(1250),
          writer.date(const BusinessDate(2026, 1, 2)),
          writer.longDate(const BusinessDate(2026, 1, 2)),
        ];
        for (final value in values) {
          expect(value, matches(RegExp('^[\u2066\u2067].*\u2069\$', dotAll: true)));
          final opened = RegExp('[\u2066\u2067]').allMatches(value).length;
          expect('\u2069'.allMatches(value).length, opened);
        }
      }
      expect(seen(ValueWriter.identifier('A-000457')), 'A-000457');
    });
  });

  group('reading', () {
    AmountProblem? problem(String typed) => switch (readAmount(typed, Currency.syp)) {
      AmountRefused(:final problem) => problem,
      AmountRead() => null,
    };
    int? minor(String typed) => switch (readAmount(typed, Currency.syp)) {
      AmountRead(:final money) => money.minor,
      AmountRefused() => null,
    };

    test('200,000 written amounts are read back as they were, in three digit sets', () {
      final random = Random(17);
      for (var run = 0; run < 200000; run += 1) {
        final value = random.nextInt(1 << 32) * (random.nextBool() ? 1 : 100);
        final money = Money(value, Currency.syp);
        final grouped = seen(western.amountDigits(money));
        final plain = grouped.replaceAll(',', '');
        final typed = switch (run % 5) {
          0 => grouped,
          1 => plain,
          2 => inSet(plain, 0x0660),
          3 => inSet(grouped, 0x06F0),
          _ => seen(arabic.amountDigits(money)),
        };
        if (minor(typed) != value) fail('$typed was read as ${minor(typed)}, not $value');
      }
    });

    test('what can be read two ways is refused', () {
      for (final typed in ['1,5', '1.500', '١.٥٠٠', '1,50', '1.500,25', '12,34,567', '1,5000', '0,500', '1.2.3', ',5', '1500,', '5.']) {
        expect(problem(typed), AmountProblem.ambiguous, reason: typed);
      }
    });

    test('one meaning only is accepted', () {
      expect(minor('1,500'), 150000);
      expect(minor('١٬٥٠٠٫٢٥'), 150025);
      expect(minor(' 1500.5 '), 150050);
      expect(minor('\u20661,500.25\u2069'), 150025);
      expect(minor('0'), 0);
      expect(problem('1,234.567'), AmountProblem.tooManyDecimals);
      expect(problem('1٫500'), AmountProblem.tooManyDecimals);
      expect(problem(''), AmountProblem.empty);
      expect(problem('.'), AmountProblem.notANumber);
      expect(problem('12a'), AmountProblem.notANumber);
      expect(problem('-5'), AmountProblem.notANumber);
      expect(problem('9' * 25), AmountProblem.tooLarge);
    });
  });
}
