import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_custom.dart';
import 'package:intl/date_time_patterns.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:intl/number_symbols.dart';
import 'package:intl/number_symbols_data.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import '../l10n/generated/strings.dart';

/// Gives every widget the one [ValueWriter] of the application, with its words from the string file.
final class Writing extends InheritedWidget {
  const Writing({required this.writer, required super.child, super.key});

  static ValueWriter of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<Writing>()!.writer;

  final ValueWriter writer;

  @override
  bool updateShouldNotify(Writing old) => old.writer != writer;
}

ValueWriter writerFrom(Strings strings, {DigitSet digits = DigitSet.western}) => ValueWriter(
  ValueWords(
    currencySymbols: {Currency.syp.code: strings.currencySyp, Currency.usd.code: strings.currencyUsd},
    months: strings.months.split('|'),
  ),
  digits: digits,
);

/// Corrects Flutter's own Arabic dates and digits, which the date and time pickers show: Syrian month names, day before
/// month, and the shop's digit set (decision 0012). Called once, before the first widget.
Future<void> correctFlutterArabic(Strings strings, {DigitSet digits = DigitSet.western}) async {
  // Flutter fills these tables the first time any language is loaded, so another one is loaded before the correction.
  await GlobalMaterialLocalizations.delegate.load(const Locale('en'));
  final zero = digits == DigitSet.western ? '0' : '\u0660';
  final months = strings.months.split('|');
  final symbols = DateFormat.y('ar').dateSymbols
    ..MONTHS = months
    ..STANDALONEMONTHS = months
    ..SHORTMONTHS = months
    ..STANDALONESHORTMONTHS = months
    ..ZERODIGIT = zero;
  initializeDateFormattingCustom(locale: 'ar', symbols: symbols, patterns: {...dateTimePatternMap()['ar']!, 'yMd': 'dd/MM/y'});
  final numbers = numberFormatSymbols['ar'] as NumberSymbols;
  numberFormatSymbols['ar'] = NumberSymbols(
    NAME: numbers.NAME,
    DECIMAL_SEP: digits == DigitSet.western ? '.' : '\u066B',
    GROUP_SEP: digits == DigitSet.western ? ',' : '\u066C',
    PERCENT: numbers.PERCENT,
    ZERO_DIGIT: zero,
    PLUS_SIGN: numbers.PLUS_SIGN,
    MINUS_SIGN: numbers.MINUS_SIGN,
    EXP_SYMBOL: numbers.EXP_SYMBOL,
    PERMILL: numbers.PERMILL,
    INFINITY: numbers.INFINITY,
    NAN: numbers.NAN,
    DECIMAL_PATTERN: numbers.DECIMAL_PATTERN,
    SCIENTIFIC_PATTERN: numbers.SCIENTIFIC_PATTERN,
    PERCENT_PATTERN: numbers.PERCENT_PATTERN,
    CURRENCY_PATTERN: numbers.CURRENCY_PATTERN,
    DEF_CURRENCY_CODE: numbers.DEF_CURRENCY_CODE,
  );
}
