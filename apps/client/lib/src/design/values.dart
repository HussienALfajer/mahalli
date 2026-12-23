import 'package:flutter/services.dart';
import 'package:mahalli_rules/mahalli_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'look.dart';
import 'writing.dart';

/// The only component that shows money. Alone, the currency stands smaller on the left of the number; in a column the
/// title carries it.
final class Amount extends StatelessWidget {
  const Amount(this.money, {super.key}) : inColumn = false, decimals = null;
  const Amount.inColumn(this.money, {required bool this.decimals, super.key}) : inColumn = true;

  final Money money;
  final bool inColumn;

  /// Whether the column shows decimals; one amount that needs them makes all of them show two.
  final bool? decimals;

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
    return Text.rich(
      TextSpan(
        text: digits,
        children: [TextSpan(text: '\u00A0${writer.symbolOf(money.currency)}', style: look.sectionTitle.muted)],
      ),
      style: look.amount,
      maxLines: 1,
    );
  }
}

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

Future<void> copyIdentifier(BuildContext context, String value) async {
  final messenger = ScaffoldMessenger.of(context);
  final copied = Strings.of(context).copied;
  await Clipboard.setData(ClipboardData(text: value));
  showMessage(messenger, copied);
}

/// A short message about what has just been done. It takes the place of the one before it: messages that wait for each other
/// would name an earlier entry while the last one is already in the list.
void showMessage(ScaffoldMessengerState messenger, String text) => messenger
  ..clearSnackBars()
  ..showSnackBar(SnackBar(content: Text(text)));
