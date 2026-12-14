import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Pale green walls with strong, plain colors on top, like enamel and radio
/// dials. Text has a contrast of at least 7:1 with its background (NFR-7),
/// checked in test/resident_screens_test.dart.
abstract final class AppColors {
  static const background = Color(0xFFE3EDE7);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF10302F);
  static const softInk = Color(0xFF324846);
  static const line = Color(0xFFBFCFC7);
  static const primary = Color(0xFF0D4A4A);
  static const help = Color(0xFF9B1230);
  static const helpTint = Color(0xFFF9E1E1);

  static const marigold = Color(0xFFF7C548);
  static const rose = Color(0xFFF6B3A5);
  static const leaf = Color(0xFFA9D59B);
  static const sky = Color(0xFFA3D0E8);

  /// Small marks on the staff boards: something to do, and all is well.
  static const todo = Color(0xFFFBE3A4);
  static const done = Color(0xFFD3EACB);
}

const appFont = 'Rubik';

/// The smallest text a resident sees (NFR-7).
const residentTextSize = 28.0;

/// The smallest height of a resident's button: 2.5 cm (NFR-7).
double get residentButtonHeight => 2.5 / 2.54 * _unitsPerInch;

/// The same on tablets. On a phone, which is only for development, the buttons
/// are lower so that the sentence still has room.
double residentButtonHeightOf(BuildContext context) =>
    MediaQuery.sizeOf(context).shortestSide < 600 ? 88 : residentButtonHeight;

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
    fontFamily: appFont,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: appFont,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      ),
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
