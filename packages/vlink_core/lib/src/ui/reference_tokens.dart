import 'package:flutter/material.dart';

/// ---------------------------------------------------------------------------
/// VLink design tokens
///
/// The old app's look (measured from its screenshots) is kept: soft mint page,
/// white cards with a thin border and very round corners, pill buttons, pill
/// bottom navigation, mint chips. Only the COLOURS are switchable:
///   kUseLegacyGreen = false -> Aqua Splash palette (Pantone 14-4812, owner's choice)
///   kUseLegacyGreen = true  -> the old app's green palette
/// Flip this one flag to compare. Nothing else in the UI code needs to change.
/// ---------------------------------------------------------------------------
const bool kUseLegacyGreen = false;

/// Optional font families. Leave null to use system fonts (smallest app size).
/// The old UI used a slab-serif for screen titles and a rounded display face for
/// headings. If you bundle fonts, keep it to 2 families, at most 4 font files,
/// subset to Latin + Tamil, and measure the size (see the prompt).
const String? kTitleFont = null;
const String? kHeadingFont = null;
const String? kBodyFont = null;

class VRadii {
  static const double card = 28;
  static const double button = 28;
  static const double chip = 20;
  static const double field = 28;
  static const double sheet = 32;
}

class VSpace {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Map marker colours (same hues as the old app).
class VMarkers {
  static const Color fuel = Color(0xFFB56D18);
  static const Color ev = Color(0xFF3D7292);
  static const Color mechanicAqua = Color(0xFF17696F);
  static const Color mechanicGreen = Color(0xFF23825A);
  static Color get mechanic => kUseLegacyGreen ? mechanicGreen : mechanicAqua;
}

// ---------------------------------------------------------------------------
// Aqua Splash palette. Aqua (#85CED1) is LIGHT: always put dark text on it.
// primary (#1E7F86) is dark enough for white text (4.7:1).
// ---------------------------------------------------------------------------
const ColorScheme _aquaLight = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF1E7F86),
  onPrimary: Colors.white,
  primaryContainer: Color(0xFFDCEFF0),
  onPrimaryContainer: Color(0xFF0B2B2E),
  secondary: Color(0xFF85CED1),
  onSecondary: Color(0xFF0B2B2E),
  secondaryContainer: Color(0xFFCBE8EA),
  onSecondaryContainer: Color(0xFF0B2B2E),
  error: Color(0xFFBD2B2B),
  onError: Colors.white,
  errorContainer: Color(0xFFFFDAD7),
  onErrorContainer: Color(0xFF7A1010),
  surface: Color(0xFFF4FBFB),
  onSurface: Color(0xFF0B2B2E),
  onSurfaceVariant: Color(0xFF566B6D),
  outline: Color(0xFF8AA3A5),
  outlineVariant: Color(0xFFCFE3E4),
  surfaceContainerLowest: Colors.white,
  surfaceContainerLow: Color(0xFFEEF7F7),
  surfaceContainer: Color(0xFFE8F2F2),
  surfaceContainerHigh: Color(0xFFE2F0F1),
  surfaceContainerHighest: Color(0xFFDCEFF0),
);

const ColorScheme _aquaDark = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF85CED1),
  onPrimary: Color(0xFF0B2B2E),
  primaryContainer: Color(0xFF17464A),
  onPrimaryContainer: Color(0xFFDCEFF0),
  secondary: Color(0xFF85CED1),
  onSecondary: Color(0xFF0B2B2E),
  secondaryContainer: Color(0xFF24565A),
  onSecondaryContainer: Color(0xFFE6F6F7),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  errorContainer: Color(0xFF93000A),
  onErrorContainer: Color(0xFFFFDAD6),
  surface: Color(0xFF0D1A1B),
  onSurface: Color(0xFFE3F1F2),
  onSurfaceVariant: Color(0xFFA9C0C2),
  outline: Color(0xFF6E8587),
  outlineVariant: Color(0xFF2C4446),
  surfaceContainerLowest: Color(0xFF122123),
  surfaceContainerLow: Color(0xFF16282A),
  surfaceContainer: Color(0xFF1A2E30),
  surfaceContainerHigh: Color(0xFF203638),
  surfaceContainerHighest: Color(0xFF263E41),
);

// ---------------------------------------------------------------------------
// Old app's green palette, sampled from the screenshots.
// ---------------------------------------------------------------------------
const ColorScheme _greenLight = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF087C57),
  onPrimary: Colors.white,
  primaryContainer: Color(0xFFDBEBE1),
  onPrimaryContainer: Color(0xFF0E1911),
  secondary: Color(0xFF68D471),
  onSecondary: Color(0xFF0E1911),
  secondaryContainer: Color(0xFFCEE9D8),
  onSecondaryContainer: Color(0xFF0E1911),
  error: Color(0xFFBD2B2B),
  onError: Colors.white,
  errorContainer: Color(0xFFFFDAD7),
  onErrorContainer: Color(0xFF7A1010),
  surface: Color(0xFFF5FCF5),
  onSurface: Color(0xFF0E1911),
  onSurfaceVariant: Color(0xFF606B63),
  outline: Color(0xFF8A988E),
  outlineVariant: Color(0xFFD3E2D8),
  surfaceContainerLowest: Colors.white,
  surfaceContainerLow: Color(0xFFEFF6EF),
  surfaceContainer: Color(0xFFEAF0EC),
  surfaceContainerHigh: Color(0xFFE6F1EB),
  surfaceContainerHighest: Color(0xFFDBEBE1),
);

const ColorScheme _greenDark = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF68D471),
  onPrimary: Color(0xFF0E1911),
  primaryContainer: Color(0xFF14513B),
  onPrimaryContainer: Color(0xFFDBEBE1),
  secondary: Color(0xFF68D471),
  onSecondary: Color(0xFF0E1911),
  secondaryContainer: Color(0xFF1E5A3F),
  onSecondaryContainer: Color(0xFFE6F1EB),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  errorContainer: Color(0xFF93000A),
  onErrorContainer: Color(0xFFFFDAD6),
  surface: Color(0xFF0E1611),
  onSurface: Color(0xFFE2EEE6),
  onSurfaceVariant: Color(0xFFA7B8AD),
  outline: Color(0xFF6E8076),
  outlineVariant: Color(0xFF2A3E32),
  surfaceContainerLowest: Color(0xFF121D16),
  surfaceContainerLow: Color(0xFF16231B),
  surfaceContainer: Color(0xFF1A2A20),
  surfaceContainerHigh: Color(0xFF203227),
  surfaceContainerHighest: Color(0xFF263B2E),
);

ColorScheme vColorScheme(Brightness b) {
  final light = b == Brightness.light;
  if (kUseLegacyGreen) return light ? _greenLight : _greenDark;
  return light ? _aquaLight : _aquaDark;
}
