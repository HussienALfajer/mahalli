import 'package:material_ui/material_ui.dart';

import 'tokens.g.dart';

/// The text styles and sizes of the running client. Read it with [Look.of]; a screen never writes a size of its own.
final class Look extends ThemeExtension<Look> {
  const Look(this.density);

  static Look of(BuildContext context) => Theme.of(context).extension<Look>()!;

  final Density density;

  bool get isDesk => identical(density, Density.desk);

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

/// Flutter's Material components in the product's colours and sizes (decision 0013). One light theme.
ThemeData appTheme(Density density) {
  final look = Look(density);
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColor.primary,
    onPrimary: AppColor.onPrimary,
    primaryContainer: AppColor.selected,
    onPrimaryContainer: AppColor.onSelected,
    secondary: AppColor.primary,
    onSecondary: AppColor.onPrimary,
    secondaryContainer: AppColor.selected,
    onSecondaryContainer: AppColor.onSelected,
    tertiary: AppColor.primary,
    onTertiary: AppColor.onPrimary,
    tertiaryContainer: AppColor.selected,
    onTertiaryContainer: AppColor.onSelected,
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
    surfaceContainerHighest: AppColor.sunken,
    outline: AppColor.lineStrong,
    outlineVariant: AppColor.line,
    surfaceTint: AppColor.surface,
  );
  final control = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.control));
  final dialog = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.dialog));
  final size = WidgetStatePropertyAll(Size(density.smallestTarget, density.control));
  const padding = WidgetStatePropertyAll(EdgeInsetsDirectional.symmetric(horizontal: AppSpace.s16));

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
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: size,
        padding: padding,
        shape: WidgetStatePropertyAll(control),
        textStyle: WidgetStatePropertyAll(look.button),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => switch (states) {
            _ when states.contains(WidgetState.disabled) => AppColor.sunken,
            _ when states.contains(WidgetState.pressed) || states.contains(WidgetState.hovered) => AppColor.primaryPressed,
            _ => AppColor.primary,
          },
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? AppColor.textMuted : AppColor.onPrimary,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: size,
        padding: padding,
        shape: WidgetStatePropertyAll(control),
        textStyle: WidgetStatePropertyAll(look.button),
        backgroundColor: const WidgetStatePropertyAll(AppColor.surface),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? AppColor.textMuted : AppColor.primary,
        ),
        side: const WidgetStatePropertyAll(BorderSide(color: AppColor.lineStrong)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        minimumSize: size,
        padding: padding,
        shape: WidgetStatePropertyAll(control),
        textStyle: WidgetStatePropertyAll(look.button),
        foregroundColor: const WidgetStatePropertyAll(AppColor.primary),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size.square(density.smallestTarget)),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? AppColor.line : AppColor.textMuted,
        ),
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
    popupMenuTheme: PopupMenuThemeData(color: AppColor.surface, shape: control, labelTextStyle: WidgetStatePropertyAll(look.body)),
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
      subHeaderForegroundColor: AppColor.textMuted,
    ),
    timePickerTheme: TimePickerThemeData(backgroundColor: AppColor.surface, shape: dialog),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColor.text,
      contentTextStyle: look.body.colored(AppColor.surface),
      behavior: SnackBarBehavior.floating,
      width: look.isDesk ? messageWidth : null,
      insetPadding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.s16,
        AppSpace.s8,
        AppSpace.s16,
        AppSpace.s16,
      ).add(EdgeInsetsDirectional.only(bottom: look.isDesk ? AppSpace.s24 : 0)).resolve(TextDirection.rtl),
      elevation: 0,
      shape: control,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColor.primary),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: AppColor.primary, selectionColor: AppColor.selected),
  );
}

OutlineInputBorder _edge(Color color, double width) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(AppRadius.control),
  borderSide: BorderSide(color: color, width: width),
);
