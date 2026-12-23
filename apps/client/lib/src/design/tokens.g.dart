// Generated from docs/design/tokens.json by scripts/tokens.mjs. Do not edit.

import 'dart:ui';

/// Each colour has one job; docs/design/README.md says which.
abstract final class AppColor {
  static const primary = Color(0xFF1E4196);
  static const primaryPressed = Color(0xFF16306F);
  static const onPrimary = Color(0xFFFFFFFF);
  static const selected = Color(0xFFD8E2FB);
  static const onSelected = Color(0xFF1B3A85);
  static const surface = Color(0xFFFFFFFF);
  static const page = Color(0xFFF3F5F9);
  static const sunken = Color(0xFFDFE4ED);
  static const line = Color(0xFFD6DCE7);
  static const lineStrong = Color(0xFF7C879B);
  static const text = Color(0xFF131926);
  static const textMuted = Color(0xFF4F5A6E);
  static const work = Color(0xFF2B3547);
  static const workSoft = Color(0xFFD5DBE5);
  static const ok = Color(0xFF17693A);
  static const okSoft = Color(0xFFE2F3E8);
  static const warn = Color(0xFF7F4B00);
  static const warnSoft = Color(0xFFFCEFD6);
  static const bad = Color(0xFFB3231B);
  static const badSoft = Color(0xFFFCE8E6);
  static const onBad = Color(0xFFFFFFFF);
}

abstract final class AppWeight {
  static const amount = FontWeight.w600;
  static const screenTitle = FontWeight.w600;
  static const sectionTitle = FontWeight.w600;
  static const body = FontWeight.w400;
  static const strong = FontWeight.w500;
  static const button = FontWeight.w600;
  static const small = FontWeight.w400;
}

abstract final class AppSpace {
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s24 = 24.0;
  static const s32 = 32.0;
}

abstract final class AppRadius {
  static const chip = 6.0;
  static const control = 8.0;
  static const panel = 10.0;
  static const dialog = 12.0;
}

const appFontFamily = 'IBM Plex Sans Arabic';
const appLineHeight = 1.5;

/// The same components in two sizes: [touch] for phones and [desk] for Windows.
final class Density {
  const Density._({
    required this.amount,
    required this.screenTitle,
    required this.sectionTitle,
    required this.body,
    required this.strong,
    required this.button,
    required this.small,
    required this.control,
    required this.smallestTarget,
    required this.row,
    required this.head,
  });

  static const touch = Density._(
    amount: 30,
    screenTitle: 20,
    sectionTitle: 17,
    body: 16,
    strong: 16,
    button: 16,
    small: 13,
    control: 52,
    smallestTarget: 48,
    row: 64,
    head: 38,
  );

  static const desk = Density._(
    amount: 30,
    screenTitle: 24,
    sectionTitle: 17,
    body: 15,
    strong: 15,
    button: 15,
    small: 13,
    control: 40,
    smallestTarget: 40,
    row: 46,
    head: 38,
  );

  final double amount;
  final double screenTitle;
  final double sectionTitle;
  final double body;
  final double strong;
  final double button;
  final double small;
  final double control;
  final double smallestTarget;
  final double row;
  final double head;
}
