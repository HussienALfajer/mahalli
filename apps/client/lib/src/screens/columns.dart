import 'package:flutter/widgets.dart';

import '../design/look.dart';
import '../design/tokens.g.dart';

/// How wide a column of numbers has to be for its [longest] value and for its [title].
double columnWidth(BuildContext context, {required String longest, required String title}) {
  final look = Look.of(context);
  final widths = [_widthOf(context, longest, look.strong), _widthOf(context, title, look.small)];
  return widths.reduce((a, b) => a > b ? a : b);
}

double _widthOf(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final width = painter.width;
  painter.dispose();
  // Digits of equal width may be a little wider than the ones measured.
  return width + AppSpace.s4;
}
