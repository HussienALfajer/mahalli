import 'package:material_ui/material_ui.dart';

import 'tokens.g.dart';

/// The text styles and sizes of the running client. Read it with [Look.of]; a screen never writes a size of its own.
final class Look extends ThemeExtension<Look> {
  const Look(this.density);

  static Look of(BuildContext context) => Theme.of(context).extension<Look>()!;

  final Density density;

  bool get isDesk => identical(density, Density.desk);

  TextStyle get total => _style(density.total, AppWeight.total);
  TextStyle get amount => _style(density.amount, AppWeight.amount);
  TextStyle get screenTitle => _style(density.screenTitle, AppWeight.screenTitle);
  TextStyle get sectionTitle => _style(density.sectionTitle, AppWeight.sectionTitle);
  TextStyle get body => _style(density.body, AppWeight.body);
  TextStyle get strong => _style(density.strong, AppWeight.strong);
  TextStyle get button => _style(density.button, AppWeight.button);
  TextStyle get small => _style(density.small, AppWeight.small);

  static TextStyle _style(double size, FontWeight weight) => TextStyle(
    fontFamily: appFontFamily,
    fontSize: size,
    fontWeight: weight,
    height: appLineHeight,
    color: AppColor.text,
    leadingDistribution: TextLeadingDistribution.even,
  );

  @override
  Look copyWith() => this;

  @override
  Look lerp(Look? other, double t) => this;
}

extension Muted on TextStyle {
  TextStyle get muted => copyWith(color: AppColor.textMuted);
  TextStyle colored(Color color) => copyWith(color: color);
}

/// A short message on a desktop is not stretched over the whole window.
const messageWidth = 480.0;

/// Flutter's Material components in the product's colours and sizes (decision 0014). One light theme.
ThemeData appTheme(Density density) {
  final look = Look(density);
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColor.primary,
    onPrimary: AppColor.onPrimary,
    primaryContainer: AppColor.selected,
    onPrimaryContainer: AppColor.text,
    secondary: AppColor.primary,
    onSecondary: AppColor.onPrimary,
    secondaryContainer: AppColor.selected,
    onSecondaryContainer: AppColor.text,
    tertiary: AppColor.primary,
    onTertiary: AppColor.onPrimary,
    tertiaryContainer: AppColor.selected,
    onTertiaryContainer: AppColor.text,
    error: AppColor.bad,
    onError: AppColor.onBad,
    errorContainer: AppColor.badSoft,
    onErrorContainer: AppColor.bad,
    surface: AppColor.surface,
    onSurface: AppColor.text,
    onSurfaceVariant: AppColor.textMuted,
    surfaceContainerLowest: AppColor.surface,
    surfaceContainerLow: AppColor.surface,
    surfaceContainer: AppColor.page,
    surfaceContainerHigh: AppColor.surface,
    surfaceContainerHighest: AppColor.page,
    outline: AppColor.lineStrong,
    outlineVariant: AppColor.line,
    surfaceTint: AppColor.surface,
  );
  final dialog = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.dialog));
  final size = WidgetStatePropertyAll(Size(density.smallestTarget, density.control));
  // The date picker gives its buttons a bar of a fixed height; larger ones would stand on its edge.
  final inPicker = WidgetStatePropertyAll(Size(density.smallestTarget, Density.desk.control));
  const padding = WidgetStatePropertyAll(EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s16));
  // The fills below are the whole answer to a pointer; Material would lay a grey film over them.
  const noFilm = WidgetStatePropertyAll(Colors.transparent);
  final filled = ButtonStyle(
    elevation: const WidgetStatePropertyAll(0),
    minimumSize: size,
    padding: padding,
    shape: buttonShape(),
    overlayColor: noFilm,
    textStyle: WidgetStatePropertyAll(look.button),
    backgroundColor: byState(AppColor.primary, hovered: AppColor.primaryHover, pressed: AppColor.primaryPressed, disabled: AppColor.sunken),
    foregroundColor: byState(AppColor.onPrimary, disabled: AppColor.textMuted),
  );
  final outlined = ButtonStyle(
    minimumSize: size,
    padding: padding,
    shape: buttonShape(),
    overlayColor: noFilm,
    textStyle: WidgetStatePropertyAll(look.button),
    backgroundColor: outlinedFill,
    foregroundColor: byState(AppColor.text, disabled: AppColor.textMuted),
    side: WidgetStateProperty.resolveWith(
      (states) => BorderSide(color: states.contains(WidgetState.disabled) ? AppColor.line : AppColor.lineStrong),
    ),
  );

  return ThemeData(
    colorScheme: scheme,
    fontFamily: appFontFamily,
    scaffoldBackgroundColor: AppColor.page,
    materialTapTargetSize: look.isDesk ? MaterialTapTargetSize.shrinkWrap : MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    splashFactory: NoSplash.splashFactory,
    extensions: [look],
    textTheme: TextTheme(
      displayLarge: look.amount,
      displayMedium: look.amount,
      displaySmall: look.amount,
      headlineLarge: look.screenTitle,
      headlineMedium: look.screenTitle,
      headlineSmall: look.screenTitle,
      titleLarge: look.screenTitle,
      titleMedium: look.strong,
      titleSmall: look.strong,
      bodyLarge: look.body,
      bodyMedium: look.body,
      bodySmall: look.small,
      labelLarge: look.button,
      labelMedium: look.small,
      labelSmall: look.small,
    ),
    dividerTheme: const DividerThemeData(color: AppColor.line, thickness: 1, space: 1),
    iconTheme: const IconThemeData(color: AppColor.textMuted, size: AppSpace.s24),
    hoverColor: AppColor.page,
    highlightColor: AppColor.selected,
    focusColor: AppColor.selected,
    filledButtonTheme: FilledButtonThemeData(style: filled),
    outlinedButtonTheme: OutlinedButtonThemeData(style: outlined),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        minimumSize: size,
        padding: padding,
        shape: buttonShape(),
        overlayColor: noFilm,
        textStyle: underlined(look, AppColor.lineStrong),
        backgroundColor: byState(Colors.transparent, hovered: AppColor.page, pressed: AppColor.selected),
        foregroundColor: byState(AppColor.text, disabled: AppColor.textMuted),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size.square(density.smallestTarget)),
        shape: buttonShape(),
        overlayColor: noFilm,
        backgroundColor: byState(Colors.transparent, hovered: AppColor.selected, pressed: AppColor.line),
        foregroundColor: byState(AppColor.textMuted, disabled: AppColor.line),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColor.surface,
      isDense: true,
      contentPadding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpace.s12,
        vertical: (density.control - density.body * appLineHeight) / 2,
      ),
      hintStyle: look.body.muted,
      suffixStyle: look.body.muted,
      border: _edge(AppColor.lineStrong, 1),
      enabledBorder: _edge(AppColor.lineStrong, 1),
      focusedBorder: _edge(AppColor.primary, 2),
      errorBorder: _edge(AppColor.bad, 2),
      focusedErrorBorder: _edge(AppColor.bad, 2),
    ),
    // Black is on, white is off; the knob stands on the other side too.
    switchTheme: SwitchThemeData(
      thumbColor: _chosenDay(AppColor.lineStrong, AppColor.onPrimary),
      trackColor: _chosenDay(AppColor.surface, AppColor.primary),
      trackOutlineColor: _chosenDay(AppColor.lineStrong, AppColor.primary),
      overlayColor: noFilm,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColor.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: const BorderSide(color: AppColor.line),
      ),
      labelTextStyle: WidgetStatePropertyAll(look.body),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColor.surface,
      shape: dialog,
      titleTextStyle: look.sectionTitle,
      contentTextStyle: look.body,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: AppColor.surface,
      shape: dialog,
      headerHeadlineStyle: look.screenTitle,
      headerForegroundColor: AppColor.text,
      // Black fill is the button that goes on. The chosen day is grey with a black edge, like everything that is chosen.
      dayShape: WidgetStateProperty.resolveWith(
        (states) => CircleBorder(side: states.contains(WidgetState.selected) ? chosenEdge : BorderSide.none),
      ),
      dayBackgroundColor: _chosenDay(Colors.transparent, AppColor.selected),
      dayForegroundColor: const WidgetStatePropertyAll(AppColor.text),
      todayBackgroundColor: _chosenDay(Colors.transparent, AppColor.selected),
      // The ring of today takes the colour of its number; see through, it leaves the width.
      todayBorder: BorderSide(color: Colors.transparent, width: chosenEdge.width),
      todayForegroundColor: _chosenDay(AppColor.textMuted, AppColor.text),
      yearBackgroundColor: _chosenDay(Colors.transparent, AppColor.selected),
      yearForegroundColor: const WidgetStatePropertyAll(AppColor.text),
      subHeaderForegroundColor: AppColor.textMuted,
      cancelButtonStyle: outlined.copyWith(minimumSize: inPicker),
      confirmButtonStyle: filled.copyWith(minimumSize: inPicker),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: AppColor.surface,
      shape: dialog,
      cancelButtonStyle: outlined,
      confirmButtonStyle: filled,
      hourMinuteColor: AppColor.surface,
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColor.surface,
        contentPadding: EdgeInsets.zero,
        enabledBorder: _edge(AppColor.lineStrong, 1),
        focusedBorder: _edge(AppColor.primary, 2),
        errorBorder: _edge(AppColor.bad, 2),
        focusedErrorBorder: _edge(AppColor.bad, 2),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      // White with a black edge, so that nobody takes it for the black button it stands above.
      backgroundColor: AppColor.surface,
      contentTextStyle: look.body,
      behavior: SnackBarBehavior.floating,
      width: look.isDesk ? messageWidth : null,
      insetPadding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.s16,
        AppSpace.s8,
        AppSpace.s16,
        AppSpace.s16,
      ).add(EdgeInsetsDirectional.only(bottom: look.isDesk ? AppSpace.s24 : 0)).resolve(TextDirection.rtl),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: const BorderSide(color: AppColor.text),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColor.primary),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: AppColor.primary, selectionColor: AppColor.selected),
  );
}

OutlineInputBorder _edge(Color color, double width) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(AppRadius.control),
  borderSide: BorderSide(color: color, width: width),
);

/// A colour of a button that answers to the pointer and to being switched off.
WidgetStateProperty<Color> byState(Color usual, {Color? hovered, Color? pressed, Color? disabled}) => WidgetStateProperty.resolveWith(
  (states) => switch (states) {
    _ when states.contains(WidgetState.disabled) => disabled ?? usual,
    _ when states.contains(WidgetState.pressed) => pressed ?? hovered ?? usual,
    _ when states.contains(WidgetState.hovered) => hovered ?? usual,
    _ => usual,
  },
);

WidgetStateProperty<Color> _chosenDay(Color usual, Color chosen) =>
    WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? chosen : usual);

/// Around what is chosen. The grey behind it is too close to white to say so on an old monitor.
const chosenEdge = BorderSide(color: AppColor.primary, width: 2);

/// Behind everything that has an edge and no fill of its own.
final outlinedFill = byState(AppColor.surface, hovered: AppColor.page, pressed: AppColor.selected);

/// Without a colour of its own, a button that is only words is known by its line.
WidgetStateProperty<TextStyle> underlined(Look look, Color line) => WidgetStateProperty.resolveWith(
  (states) => states.contains(WidgetState.disabled)
      ? look.button
      : look.button.copyWith(decoration: TextDecoration.underline, decorationColor: line),
);

/// The corners of a button, and the ring around it while the keyboard stands on it. A tap leaves no ring.
WidgetStateProperty<OutlinedBorder> buttonShape({double radius = AppRadius.control, Color ring = AppColor.primary}) {
  final corners = BorderRadius.circular(radius);
  return WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.focused) && FocusManager.instance.highlightMode == FocusHighlightMode.traditional
        ? _Ringed(borderRadius: corners, ring: ring)
        : RoundedRectangleBorder(borderRadius: corners),
  );
}

/// A shape with a ring outside its edge. The gap keeps the ring visible around a button of the same colour.
final class _Ringed extends RoundedRectangleBorder {
  const _Ringed({required this.ring, super.side, super.borderRadius});

  static const _gap = 2.0;
  static const _width = 3.0;

  final Color ring;

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    super.paint(canvas, rect, textDirection: textDirection);
    canvas.drawRRect(
      borderRadius.resolve(textDirection).toRRect(rect).inflate(_gap + _width / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _width
        ..color = ring,
    );
  }

  @override
  _Ringed copyWith({BorderSide? side, BorderRadiusGeometry? borderRadius}) =>
      _Ringed(ring: ring, side: side ?? this.side, borderRadius: borderRadius ?? this.borderRadius);

  // The ring is there at once and gone at once: whoever moves by keyboard looks for it.
  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => this;

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b;

  @override
  bool operator ==(Object other) => other is _Ringed && other.ring == ring && other.side == side && other.borderRadius == borderRadius;

  @override
  int get hashCode => Object.hash(ring, side, borderRadius);
}
