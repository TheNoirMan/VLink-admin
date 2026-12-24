import 'package:flutter/material.dart';
import 'reference_tokens.dart';

/// Build the app theme. Use: MaterialApp(theme: vTheme(Brightness.light),
/// darkTheme: vTheme(Brightness.dark), themeMode: ...)
ThemeData vTheme(Brightness brightness) {
  final cs = vColorScheme(brightness);
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    fontFamily: kBodyFont,
    brightness: brightness,
  );

  TextStyle? st(TextStyle? t, {String? family, FontWeight? weight, double? size, Color? color, double? spacing}) =>
      t?.copyWith(
        fontFamily: family,
        fontWeight: weight,
        fontSize: size,
        color: color,
        letterSpacing: spacing,
        height: 1.25,
      );

  final t = base.textTheme;
  final textTheme = t.copyWith(
    // Screen titles (app bar). NOTE: no extra letter-spacing: the old UI's wide
    // tracking made words look broken ("Prof i le").
    titleLarge: st(t.titleLarge, family: kTitleFont, weight: FontWeight.w600, size: 26, color: cs.onSurface, spacing: 0),
    // Section headings.
    titleMedium: st(t.titleMedium, family: kHeadingFont, weight: FontWeight.w700, size: 20, color: cs.onSurface, spacing: 0),
    titleSmall: st(t.titleSmall, weight: FontWeight.w700, size: 16, color: cs.onSurface),
    headlineSmall: st(t.headlineSmall, family: kHeadingFont, weight: FontWeight.w800, size: 30, color: cs.onSurface, spacing: 0),
    bodyLarge: st(t.bodyLarge, size: 16, color: cs.onSurface),
    bodyMedium: st(t.bodyMedium, size: 14, color: cs.onSurfaceVariant),
    labelLarge: st(t.labelLarge, weight: FontWeight.w700, size: 16),
    labelSmall: st(t.labelSmall, weight: FontWeight.w800, size: 12, color: cs.primary, spacing: 1.2),
  );

  return base.copyWith(
    scaffoldBackgroundColor: cs.surface,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: cs.surface,
      foregroundColor: cs.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge,
    ),
    dividerTheme: DividerThemeData(color: cs.outlineVariant, thickness: 1, space: 1),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? cs.onPrimary : cs.outline),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? cs.primary : cs.surfaceContainerHigh),
      trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? cs.primary : cs.outline),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: cs.primary,
      inactiveTrackColor: cs.surfaceContainerHigh,
      thumbColor: cs.primary,
    ),
  );
}
