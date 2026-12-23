import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mahalli/src/design/look.dart';
import 'package:mahalli/src/design/tokens.g.dart';
import 'package:mahalli/src/design/writing.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import 'support/device.dart';

/// Arabic sentences with a value inside, where the order goes wrong when a value is not isolated.
List<String> _mixed(ValueWriter writer) {
  const id = ValueWriter.identifier;
  return [
    'المبلغ ${writer.amount(const Money(2551000, Currency.syp))} نقدًا',
    'الباقي ${writer.amount(const Money(-30026, Currency.syp))} على الحساب',
    'السعر ${writer.amount(const Money(30000, Currency.usd))} للقطعة',
    'من ${writer.amount(const Money(100000, Currency.syp))} إلى ${writer.amount(const Money(250000, Currency.syp))}',
    'الفاتورة ${id('A-000457')} بتاريخ ${writer.date(const BusinessDate(2026, 12, 23))}',
    'IMEI ${id('356938035643809')} مسجّل من قبل',
    'واتساب ${id('+963 944 123 456')} للزبون',
    'جهاز ${id('Samsung Galaxy A15 128GB')} مستعمل',
    'شاحن ${id('25W')} عدد ${writer.count(1250)}',
    'ضمان حتى ${writer.longDate(const BusinessDate(2027, 1, 3))}',
    '${id('iPhone 13 Pro')} (${id('A2638')}) بسعر ${writer.amount(const Money(82550, Currency.usd))}!',
    'آخر مزامنة ${writer.time(DateTime.utc(2026, 12, 23, 7, 42), ShopTimeZone.damascus)}، وبعد ${writer.countdown(const Duration(seconds: 90))}',
  ];
}

void main() {
  setUpAll(loadFonts);

  for (final digits in DigitSet.values) {
    testWidgets('mixed values and the date picker (${digits.name})', (tester) async {
      tester.view
        ..physicalSize = const Size(1440, 1520)
        ..devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await correctFlutterArabic(strings, digits: digits);
      final writer = writerFrom(strings, digits: digits);
      const look = Look(Density.touch);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: appTheme(Density.touch),
          // A locale of its own for each set, because Flutter keeps the first one it made. The product has one set.
          locale: Locale('ar', digits == DigitSet.western ? null : 'SY'),
          supportedLocales: const [Locale('ar'), Locale('ar', 'SY')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(AppSpace.s16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpace.s12,
                      children: [for (final line in _mixed(writer)) Text(line, style: look.body)],
                    ),
                  ),
                ),
                Expanded(
                  child: DatePickerDialog(
                    initialDate: DateTime(2026, 12, 23),
                    firstDate: DateTime(2026),
                    lastDate: DateTime(2100),
                    currentDate: DateTime(2026, 12, 20),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final zero = digits == DigitSet.western ? '23' : '٢٣';
      expect(find.text(zero), findsOneWidget);
      expect(find.textContaining('كانون الأول'), findsWidgets);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('approved/writing-${digits.name}.png'));
    });
  }

  test('the font has every character of the string file, and of the values the writer makes', () async {
    final arb = jsonDecode(File('lib/src/l10n/app_ar.arb').readAsStringSync()) as Map<String, Object?>;
    final text = [
      for (final MapEntry(:key, :value) in arb.entries)
        if (!key.startsWith('@') && value is String) value,
      for (final digits in DigitSet.values) ..._mixed(writerFrom(strings, digits: digits)),
    ].join();
    // Isolates are never drawn, and a line break is not a letter.
    final wanted = text.runes.toSet()..removeAll([0x2066, 0x2067, 0x2068, 0x2069, 0x0A]);
    for (final weight in ['Regular', 'Medium', 'SemiBold']) {
      final font = await rootBundle.load('assets/fonts/IBMPlexSansArabic-$weight.ttf');
      final has = _charactersOf(font);
      expect(wanted.difference(has).map(String.fromCharCode), isEmpty, reason: weight);
    }
  });
}

/// The characters a TrueType font maps to a glyph, read from its `cmap` table (formats 4 and 12).
Set<int> _charactersOf(ByteData font) {
  int tableAt(String tag) {
    for (var i = 0; i < font.getUint16(4); i += 1) {
      final record = 12 + i * 16;
      if (String.fromCharCodes([for (var j = 0; j < 4; j += 1) font.getUint8(record + j)]) == tag) return font.getUint32(record + 8);
    }
    throw StateError('The font has no $tag table');
  }

  final cmap = tableAt('cmap');
  final characters = <int>{};
  for (var i = 0; i < font.getUint16(cmap + 2); i += 1) {
    final sub = cmap + font.getUint32(cmap + 4 + i * 8 + 4);
    switch (font.getUint16(sub)) {
      case 4:
        final segments = font.getUint16(sub + 6) ~/ 2;
        final (ends, starts) = (sub + 14, sub + 16 + segments * 2);
        final (deltas, offsets) = (starts + segments * 2, starts + segments * 4);
        for (var s = 0; s < segments; s += 1) {
          final (start, end) = (font.getUint16(starts + s * 2), font.getUint16(ends + s * 2));
          final (delta, offset) = (font.getUint16(deltas + s * 2), font.getUint16(offsets + s * 2));
          for (var c = start; c <= end && c != 0xFFFF; c += 1) {
            final glyph = offset == 0 ? c + delta : font.getUint16(offsets + s * 2 + offset + (c - start) * 2);
            if (glyph & 0xFFFF != 0) characters.add(c);
          }
        }
      case 12:
        for (var g = 0; g < font.getUint32(sub + 12); g += 1) {
          final group = sub + 16 + g * 12;
          for (var c = font.getUint32(group); c <= font.getUint32(group + 4); c += 1) {
            characters.add(c);
          }
        }
    }
  }
  return characters;
}
