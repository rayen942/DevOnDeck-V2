import 'package:flutter/material.dart';

/// Palette identique à celle du site web (tailwind.config.js).
const Color brandColor = Color(0xFF0A66C2);
const Color brandDark = Color(0xFF004182);
const Color brandSoft = Color(0xFFE8F1FA);
const Color canvasColor = Color(0xFFF3F2EF);
const Color inkColor = Color(0xFF191919);
const Color mutedColor = Color(0xFF666666);
const Color lineColor = Color(0xFFE0DFDC);
const Color errorRed = Color(0xFFDC2626);

OutlineInputBorder _border(Color color, {double width = 1}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color, width: width),
  );
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: brandColor).copyWith(
    primary: brandColor,
    onPrimary: Colors.white,
    primaryContainer: brandSoft,
    onPrimaryContainer: brandColor,
    onSurface: inkColor,
    error: errorRed,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: canvasColor,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: inkColor,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
      prefixIconColor: mutedColor,
      suffixIconColor: mutedColor,
      errorStyle: const TextStyle(color: errorRed, fontSize: 14),
      border: _border(lineColor),
      enabledBorder: _border(lineColor),
      focusedBorder: _border(brandColor, width: 2),
      errorBorder: _border(errorRed),
      focusedErrorBorder: _border(errorRed, width: 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: brandColor,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0x990A66C2),
        disabledForegroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: brandColor,
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        side: const BorderSide(color: brandColor, width: 2),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: brandColor,
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
  );
}
