import 'package:flutter/material.dart';
import 'package:bcsv_flutter_project/presentation/shared/theme/app_colors.dart';
import 'package:bcsv_flutter_project/presentation/shared/theme/app_spacing.dart';
import 'package:bcsv_flutter_project/presentation/shared/theme/glass_tokens.dart';

class AppTheme {
  AppTheme._();

  static const String fontFamily = 'NotoSansKR';

  // ============================================================================
  // Light Theme
  // ============================================================================

  static final ThemeData light = ThemeData(
    brightness: Brightness.light,
    fontFamily: fontFamily,
    scaffoldBackgroundColor: AppColors.paper50,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.gold500,
      onPrimary: AppColors.navy900,
      primaryContainer: AppColors.gold100,
      onPrimaryContainer: AppColors.gold700,
      secondary: AppColors.umber900,
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: AppColors.umber900,
      onSecondaryContainer: Color(0xFFFFFFFF),
      tertiary: AppColors.gold700,
      onTertiary: Color(0xFFFFFFFF),
      surface: AppColors.paper50,
      onSurface: AppColors.navy900,
      error: AppColors.error,
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFF9DEDC),
      onErrorContainer: Color(0xFF410E0B),
      outline: Color(0x140C1B21),
      outlineVariant: Color(0x290C1B21),
    ),
    inputDecorationTheme: _inputDecorationTheme(AppColors.paper50),
    extensions: const [
      GlassTokens(
        enabled: true,
        surface: Color(0x8CFFFFFF),
        border: Color(0xB3FFFFFF),
        blurSigma: 20,
        accentStrong: AppColors.gold700,
        navInactive: AppColors.slate600,
      ),
    ],
  );

  // ============================================================================
  // Dark Theme
  // ============================================================================

  static final ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    fontFamily: fontFamily,
    scaffoldBackgroundColor: const Color(0xFF0D1418),
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.gold400,
      onPrimary: Color(0xFF1B140A),
      primaryContainer: Color(0x29D9AF78),
      onPrimaryContainer: AppColors.ivory50,
      secondary: AppColors.navy750,
      onSecondary: AppColors.ivory50,
      secondaryContainer: AppColors.navy750,
      onSecondaryContainer: AppColors.ivory50,
      tertiary: AppColors.gold400,
      onTertiary: Color(0xFF1B140A),
      surface: Color(0xFF0D1418),
      onSurface: AppColors.ivory50,
      error: AppColors.errorDark,
      onError: Color(0xFF601410),
      errorContainer: Color(0xFF8C1D18),
      onErrorContainer: Color(0xFFF9DEDC),
      outline: Color(0x1FF5F1E8),
      outlineVariant: Color(0x33F5F1E8),
    ),
    inputDecorationTheme: _inputDecorationTheme(const Color(0xFF16232A)),
    extensions: const [
      GlassTokens(
        enabled: true,
        surface: Color(0x9E1E2D35),
        border: Color(0x24FFFFFF),
        blurSigma: 20,
        accentStrong: AppColors.gold400,
        navInactive: Color(0x8CF5F1E8),
      ),
    ],
  );

  // ============================================================================
  // Sepia Theme — flat (no glass)
  // ============================================================================

  static final ThemeData sepia = ThemeData(
    brightness: Brightness.light,
    fontFamily: fontFamily,
    scaffoldBackgroundColor: AppColors.sepiaParchment,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.gold500,
      onPrimary: AppColors.navy900,
      primaryContainer: Color(0xFFE8D4B0),
      onPrimaryContainer: AppColors.sepiaInk,
      secondary: AppColors.sepiaInk,
      onSecondary: AppColors.sepiaParchment,
      secondaryContainer: AppColors.sepiaInk,
      onSecondaryContainer: AppColors.sepiaParchment,
      tertiary: AppColors.gold700,
      onTertiary: Color(0xFFFFFFFF),
      surface: AppColors.sepiaParchment,
      onSurface: AppColors.sepiaInk,
      error: AppColors.error,
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFF9DEDC),
      onErrorContainer: Color(0xFF410E0B),
      outline: Color(0x1A4B3832),
      outlineVariant: Color(0x294B3832),
    ),
    inputDecorationTheme: _inputDecorationTheme(AppColors.sepiaParchment),
    extensions: const [
      GlassTokens(
        enabled: false,
        surface: Color(0xFFFBF6E9),
        border: Color(0x1A4B3832),
        blurSigma: 0,
        accentStrong: AppColors.gold700,
        navInactive: AppColors.slate600,
      ),
    ],
  );

  // ============================================================================
  // Helpers
  // ============================================================================

  static InputDecorationTheme _inputDecorationTheme(Color fillColor) {
    return InputDecorationTheme(
      filled: true,
      fillColor: fillColor,
      hintStyle: TextStyle(color: Colors.grey.shade500),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.inputBorderRadius),
        borderSide: BorderSide.none,
      ),
    );
  }

  static ThemeData getThemeByIndex(int index) {
    switch (index) {
      case 1:
        return dark;
      case 2:
        return sepia;
      default:
        return light;
    }
  }

  static List<ThemeData> get allThemes => [light, dark, sepia];

  static List<String> get themeNames => ['Light', 'Dark', 'Sepia'];
}
