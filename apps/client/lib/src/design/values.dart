import 'package:flutter/services.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'look.dart';
import 'tokens.g.dart';
import 'writing.dart';

/// The only component that shows money. Alone, the currency stands smaller on the left of the number; in a column the
/// title carries it.
final class Amount extends StatelessWidget {
  const Amount(this.money, {this.decimals, this.inOldPounds = false, super.key}) : isTotal = false, inColumn = false;

  /// The one number a screen is about.
  const Amount.total(this.money, {this.decimals, this.inOldPounds = false, super.key}) : isTotal = true, inColumn = false;
  const Amount.inColumn(this.money, {required bool this.decimals, super.key}) : isTotal = false, inColumn = true, inOldPounds = false;

  final Money money;
  final bool isTotal;
  final bool inColumn;

  /// Whether two decimals are shown. In a column, one amount that needs them makes all of them show two; a rate always
  /// does. Null: only when there are piastres.
  final bool? decimals;

  /// Whether the same amount in old pounds stands below it. The shop decides (S-002, BR-20); USD never has one.
  final bool inOldPounds;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final writer = Writing.of(context);
    final digits = writer.amountDigits(money, decimals: decimals);
    if (inColumn) {
      return Text(
        digits,
        textDirection: TextDirection.ltr,
        maxLines: 1,
        style: look.strong.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      );
    }
    final alone = Text.rich(
      TextSpan(
        text: digits,
        children: [TextSpan(text: '\u00A0${writer.symbolOf(money.currency)}', style: look.sectionTitle.muted)],
      ),
      style: isTotal ? look.total : look.amount,
      maxLines: 1,
    );
    if (!inOldPounds || money.currency != Currency.syp) return alone;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        alone,
        Text(oldPounds(context, money), style: look.body.muted),
      ],
    );
  }
}

/// «15,750 بالليرة القديمة»: an amount in new pounds, in the ones that a paper ledger or a habit still counts in.
String oldPounds(BuildContext context, Money pounds) => Strings.of(context).inOldPounds(Writing.of(context).count(inOldPounds(pounds)));

/// A document number, a code, an address, an IMEI: always left to right, always Western digits, copied by a long press.
final class Identifier extends StatelessWidget {
  const Identifier(this.value, {this.style, super.key});

  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onLongPress: () => copyIdentifier(context, value),
    child: Text(ValueWriter.identifier(value), textDirection: TextDirection.ltr, maxLines: 1, style: style ?? Look.of(context).strong),
  );
}

/// An identifier somebody carries to another device: its name, the value, and a button that copies it.
final class ShownValue extends StatelessWidget {
  const ShownValue({required this.label, required this.value, required this.style, super.key});

  final String label;
  final String value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColor.surface,
      border: Border.all(color: AppColor.line),
      borderRadius: BorderRadius.circular(AppRadius.control),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.s12, AppSpace.s8, AppSpace.s4, AppSpace.s8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Look.of(context).small.muted),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Identifier(value, style: style),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => copyIdentifier(context, value),
            icon: const Icon(Icons.copy_outlined),
            tooltip: '${Strings.of(context).copy}: $label',
          ),
        ],
      ),
    ),
  );
}

Future<void> copyIdentifier(BuildContext context, String value) async {
  final messenger = ScaffoldMessenger.of(context);
  final copied = Strings.of(context).copied;
  await Clipboard.setData(ClipboardData(text: value));
  showMessage(messenger, copied);
}

/// A short message about what has just been done. It takes the place of the one before it: messages that wait for each other
/// would name an earlier entry while the last one is already in the list.
///
/// [isNotice]: something happened to the person that they did not do.
void showMessage(ScaffoldMessengerState messenger, String text, {bool isNotice = false}) => messenger
  ..clearSnackBars()
  ..showSnackBar(
    SnackBar(
      content: Row(
        spacing: AppSpace.s12,
        children: [
          if (isNotice) const Icon(Icons.info_outline) else const Icon(Icons.check, color: AppColor.ok),
          Expanded(child: Text(text)),
        ],
      ),
    ),
  );
