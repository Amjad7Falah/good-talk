import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Colors with a contrast of at least 7:1 between text and background (NFR-7).
/// Checked in test/theme_test.dart.
abstract final class AppColors {
  static const background = Color(0xFFFBF8F2);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF16273A);
  static const softInk = Color(0xFF44505E);
  static const line = Color(0xFFC9C6BB);
  static const primary = Color(0xFF123F6B);
  static const help = Color(0xFF8C1515);
  static const helpTint = Color(0xFFFBE9E7);

  static const topicPast = Color(0xFFF6E3C0);
  static const topicInterests = Color(0xFFD5E8CF);
  static const topicListening = Color(0xFFD3E4F5);
  static const topicFree = Color(0xFFE8DCF0);
}

/// The smallest text a resident sees (NFR-7).
const residentTextSize = 28.0;

/// The smallest height of a resident's button: 2.5 cm (NFR-7).
double get residentButtonHeight => 2.5 / 2.54 * _unitsPerInch;

/// Flutter's units in one inch. A browser can't know the real size of its
/// screen, so there the result must be checked with a ruler.
double get _unitsPerInch {
  if (kIsWeb) return 96;
  return defaultTargetPlatform == TargetPlatform.iOS ? 132 : 160;
}

ThemeData buildTheme() {
  final colors = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    error: AppColors.help,
  );
  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
    ),
    cardTheme: const CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: AppColors.line),
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(),
    ),
    filledButtonTheme: const FilledButtonThemeData(
      style: ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(64, 48))),
    ),
    outlinedButtonTheme: const OutlinedButtonThemeData(
      style: ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(64, 48))),
    ),
  );
}
