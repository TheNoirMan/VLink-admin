import 'package:flutter/material.dart';

/// Pantone 14-4812 TCX Aqua Splash color tokens (VLink Spec §4).
///
/// White text on [brand] fails WCAG contrast (1.79:1). Always pair [brand]
/// fills with [brandInk] (`#0B2B2E`, 8.39:1 contrast), and use [brandDeep]
/// (`#1E7F86`, 4.73:1 contrast) when white text is required.
@immutable
class VLinkColors extends ThemeExtension<VLinkColors> {
  const VLinkColors({
    required this.brand,
    required this.brandInk,
    required this.brandDeep,
    required this.brandDeeper,
    required this.brandTint,
    required this.success,
    required this.warning,
    required this.error,
  });

  final Color brand;
  final Color brandInk;
  final Color brandDeep;
  final Color brandDeeper;
  final Color brandTint;
  final Color success;
  final Color warning;
  final Color error;

  static const VLinkColors light = VLinkColors(
    brand: Color(0xFF85CED1),
    brandInk: Color(0xFF0B2B2E),
    brandDeep: Color(0xFF1E7F86),
    brandDeeper: Color(0xFF17696F),
    brandTint: Color(0xFFE6F6F7),
    success: Color(0xFF0E6F4E),
    warning: Color(0xFF9A5B00),
    error: Color(0xFFB3261E),
  );

  @override
  VLinkColors copyWith({
    Color? brand,
    Color? brandInk,
    Color? brandDeep,
    Color? brandDeeper,
    Color? brandTint,
    Color? success,
    Color? warning,
    Color? error,
  }) {
    return VLinkColors(
      brand: brand ?? this.brand,
      brandInk: brandInk ?? this.brandInk,
      brandDeep: brandDeep ?? this.brandDeep,
      brandDeeper: brandDeeper ?? this.brandDeeper,
      brandTint: brandTint ?? this.brandTint,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
    );
  }

  @override
  VLinkColors lerp(ThemeExtension<VLinkColors>? other, double t) {
    if (other is! VLinkColors) return this;
    return VLinkColors(
      brand: Color.lerp(brand, other.brand, t) ?? brand,
      brandInk: Color.lerp(brandInk, other.brandInk, t) ?? brandInk,
      brandDeep: Color.lerp(brandDeep, other.brandDeep, t) ?? brandDeep,
      brandDeeper: Color.lerp(brandDeeper, other.brandDeeper, t) ?? brandDeeper,
      brandTint: Color.lerp(brandTint, other.brandTint, t) ?? brandTint,
      success: Color.lerp(success, other.success, t) ?? success,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      error: Color.lerp(error, other.error, t) ?? error,
    );
  }
}

/// Application theme builder using system fonts only (no bundled font files).
class VLinkTheme {
  const VLinkTheme._();

  /// System dark mode keeps the approved Aqua Splash brand while switching
  /// surfaces and text for low-light use.
  static ThemeData dark() {
    const colors = VLinkColors.light;
    final scheme = ColorScheme.dark(
      primary: colors.brand,
      onPrimary: colors.brandInk,
      secondary: colors.brand,
      onSecondary: colors.brandInk,
      surface: const Color(0xFF102326),
      onSurface: Colors.white,
      error: colors.error,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0B1719),
      extensions: const [colors],
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF102326),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF102326),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF172F33),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      textTheme: ThemeData.dark().textTheme.apply(bodyColor: Colors.white),
    );
  }

  static ThemeData light() {
    const colors = VLinkColors.light;

    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: colors.brand,
      onPrimary: colors.brandInk,
      primaryContainer: colors.brandTint,
      onPrimaryContainer: colors.brandInk,
      secondary: colors.brandDeep,
      onSecondary: Colors.white,
      secondaryContainer: colors.brandTint,
      onSecondaryContainer: colors.brandDeeper,
      error: colors.error,
      onError: Colors.white,
      surface: Colors.white,
      onSurface: colors.brandInk,
      surfaceContainerHighest: colors.brandTint,
      outline: colors.brandDeep,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.brandTint,
      extensions: const [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.brand,
        foregroundColor: colors.brandInk,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colors.brandInk,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.brand,
          foregroundColor: colors.brandInk,
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.brandDeep,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.brandDeep,
          side: BorderSide(color: colors.brandDeep, width: 1.5),
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.brand.withAlpha(120)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.brandDeep),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.brand.withAlpha(180)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.brandDeep, width: 2),
        ),
      ),
      textTheme: TextTheme(
        displaySmall: TextStyle(
          color: colors.brandInk,
          fontSize: 28,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          color: colors.brandInk,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: colors.brandInk,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: colors.brandInk, fontSize: 16),
        bodyMedium: TextStyle(color: colors.brandInk, fontSize: 14),
        labelLarge: TextStyle(
          color: colors.brandInk,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

extension VLinkColorsContext on BuildContext {
  VLinkColors get vlinkColors =>
      Theme.of(this).extension<VLinkColors>() ?? VLinkColors.light;
}
