import 'business_date.dart';
import 'customer_price.dart';
import 'money.dart';
import 'rates.dart';

enum DigitSet { western, arabicIndic }

/// The words the writer needs. They come from the string file, so that no Arabic is written in code (decision 0012).
final class ValueWords {
  const ValueWords({required this.currencySymbols, required this.months});

  /// By currency code.
  final Map<String, String> currencySymbols;

  /// Twelve names in the Syrian form, January first.
  final List<String> months;
}

/// Writes every number, amount and date a person sees. No other code formats one (decision 0012).
///
/// Each value is wrapped in direction isolates, so the Arabic text around it cannot reorder it. The isolates draw nothing.
final class ValueWriter {
  const ValueWriter(this.words, {this.digits = DigitSet.western});

  final ValueWords words;
  final DigitSet digits;

  static const _ltr = '\u2066';
  static const _rtl = '\u2067';
  static const _end = '\u2069';
  static const _noBreakSpace = '\u00A0';

  /// `25,510 ل.س`: the number, then the currency on its left. Piastres are hidden when there are none.
  String amount(Money money, {bool? decimals, bool signed = false}) =>
      '$_rtl${amountDigits(money, decimals: decimals, signed: signed)}$_noBreakSpace${symbolOf(money.currency)}$_end';

  /// The digits alone, for a column whose title carries the currency, or for the amount component. Not [grouped] is the
  /// way a person types them. A difference is [signed]: a plus says that it was added.
  String amountDigits(Money money, {bool? decimals, bool grouped = true, bool signed = false}) {
    final unit = money.currency.unit;
    final minor = BigInt.from(money.minor).abs();
    final digits = (minor ~/ unit).toString();
    final whole = grouped ? _grouped(digits) : digits;
    final showDecimals = (decimals ?? money.hasFraction) && money.currency.decimals > 0;
    final fraction = showDecimals ? '.${minor.remainder(unit).toString().padLeft(money.currency.decimals, '0')}' : '';
    final sign = money.isNegative
        ? '-'
        : signed && !money.isZero
        ? '+'
        : '';
    return _isolated('$sign$whole$fraction');
  }

  /// `157.50`: a rate always shows its two decimals.
  String rate(ExchangeRate rate) => amountDigits(rate.ofOneDollar, decimals: true);

  /// `9,900%`
  String percent(int value) => _isolated('${_grouped('$value')}%');

  /// The one function that writes a price for a customer, on anything they see, hear read out or are sent (S-002, BR-19).
  ///
  /// [rates] are the rates kept with what the amount is made of, one for each line, and null for a fixed local price. The
  /// equivalent in USD is written only where the shop chose it and one rate made the whole amount.
  String forCustomer(Money pounds, {required Iterable<ExchangeRate?> rates, required CustomerSees sees}) {
    if (pounds.currency != Currency.syp) throw CurrencyMismatch(pounds.currency, Currency.syp);
    final kept = rates.toSet();
    final rate = sees == CustomerSees.withUsd && kept.length == 1 ? kept.single : null;
    if (rate == null) return amount(pounds);
    return '$_rtl${amount(pounds)} (${amount(convert(pounds, rate).amount)})$_end';
  }

  String symbolOf(Currency currency) => words.currencySymbols[currency.code] ?? currency.code;

  /// When one amount of a column has a part smaller than one, all of them show their decimals.
  static bool columnNeedsDecimals(Iterable<Money> column) => column.any((money) => money.hasFraction);

  /// A count: `1,250`. Not [grouped] is the way a person types it.
  String count(int value, {bool grouped = true}) {
    final digits = BigInt.from(value).abs().toString();
    return _isolated('${value < 0 ? '-' : ''}${grouped ? _grouped(digits) : digits}');
  }

  /// `23/12/2026`
  String date(BusinessDate date) => _isolated('${_two(date.day)}/${_two(date.month)}/${date.year}');

  /// `23 كانون الأول 2026`
  String longDate(BusinessDate date) =>
      '$_rtl${_isolated('${date.day}')} ${words.months[date.month - 1]} ${_isolated('${date.year}')}$_end';

  /// `10:42`, in the shop's time zone.
  String time(DateTime instant, ShopTimeZone zone) {
    final local = zone.wallClock(instant);
    return _isolated('${_two(local.hour)}:${_two(local.minute)}');
  }

  /// `1:30` for a countdown.
  String countdown(Duration left) => _isolated('${left.inMinutes}:${_two(left.inSeconds.remainder(60))}');

  /// An IMEI, a phone number, a document number, a model name, a code: copied, scanned or dialled, so its digits are
  /// Western in both settings.
  static String identifier(String value) => '$_ltr$value$_end';

  String _isolated(String western) => '$_ltr${digits == DigitSet.western ? western : _toArabicIndic(western)}$_end';

  static String _two(int value) => '$value'.padLeft(2, '0');

  static String _grouped(String digits) => digits.replaceAllMapped(RegExp(r'\B(?=(?:\d{3})+$)'), (_) => ',');

  static String _toArabicIndic(String western) => String.fromCharCodes([
    for (final unit in western.codeUnits)
      switch (unit) {
        >= 0x30 && <= 0x39 => unit - 0x30 + 0x0660,
        0x2C => 0x066C,
        0x2E => 0x066B,
        _ => unit,
      },
  ]);
}
