import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

abstract final class AppTheme {
  // Indigo-blue — modern navigation accent
  static const seed = Color(0xFF4361EE);
  static const _textDark = Color(0xFF1A1A2E);
  static const _textMid = Color(0xFF5A5A7A);
  static const _textLight = Color(0xFF9898B8);
  static const _bg = Color(0xFFF5F5FF);

  static final light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: _bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: _textDark,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      titleTextStyle: TextStyle(
        color: _textDark,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontSize: 34, fontWeight: FontWeight.w800,
        letterSpacing: -1.2, color: _textDark,
      ),
      displayMedium: TextStyle(
        fontSize: 28, fontWeight: FontWeight.w700,
        letterSpacing: -0.8, color: _textDark,
      ),
      headlineLarge: TextStyle(
        fontSize: 26, fontWeight: FontWeight.w700,
        letterSpacing: -0.5, color: _textDark,
      ),
      headlineMedium: TextStyle(
        fontSize: 22, fontWeight: FontWeight.w700,
        letterSpacing: -0.3, color: _textDark,
      ),
      titleLarge: TextStyle(
        fontSize: 18, fontWeight: FontWeight.w700,
        letterSpacing: -0.2, color: _textDark,
      ),
      titleMedium: TextStyle(
        fontSize: 16, fontWeight: FontWeight.w600,
        letterSpacing: -0.1, color: _textDark,
      ),
      titleSmall: TextStyle(
        fontSize: 14, fontWeight: FontWeight.w600,
        color: _textDark,
      ),
      bodyLarge: TextStyle(
        fontSize: 16, fontWeight: FontWeight.w400,
        height: 1.55, color: _textMid,
      ),
      bodyMedium: TextStyle(
        fontSize: 14, fontWeight: FontWeight.w400,
        height: 1.5, color: _textMid,
      ),
      bodySmall: TextStyle(
        fontSize: 12, fontWeight: FontWeight.w400,
        height: 1.4, color: _textLight,
      ),
      labelLarge: TextStyle(
        fontSize: 14, fontWeight: FontWeight.w600,
        letterSpacing: 0.1, color: _textDark,
      ),
      labelMedium: TextStyle(
        fontSize: 12, fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
      labelSmall: TextStyle(
        fontSize: 10, fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: EdgeInsets.zero,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
          letterSpacing: 0.1,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
  );

  static final dark = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
  );
}

/// Soft layered shadow used on floating cards
List<BoxShadow> cardShadow({double opacity = 1.0}) => [
  BoxShadow(
    color: const Color(0xFF4361EE).withValues(alpha: 0.07 * opacity),
    blurRadius: 24,
    offset: const Offset(0, 8),
  ),
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.04 * opacity),
    blurRadius: 6,
    offset: const Offset(0, 2),
  ),
];

/// Shadow for floating UI elements on top of the map
List<BoxShadow> floatingShadow() => [
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.14),
    blurRadius: 12,
    offset: const Offset(0, 4),
  ),
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.06),
    blurRadius: 4,
    offset: const Offset(0, 1),
  ),
];
