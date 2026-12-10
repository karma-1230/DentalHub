import 'package:flutter/material.dart';

class AppTheme {
  static const paper = Color(0xFFF4F0E7);
  static const ink = Color(0xFF171717);
  static const signal = Color(0xFFD8FF35);
  static const muted = Color(0xFF68645D);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: ink,
      brightness: Brightness.light,
      primary: ink,
      onPrimary: paper,
      secondary: signal,
      onSecondary: ink,
      surface: paper,
      onSurface: ink,
      error: const Color(0xFFB42318),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: paper,
      appBarTheme: const AppBarTheme(
        backgroundColor: ink,
        foregroundColor: paper,
        centerTitle: false,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: paper,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.4,
        ),
        shape: Border(
          bottom: BorderSide(color: ink, width: 3),
        ),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFFFFFDF7),
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: ink, width: 2),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: signal,
          foregroundColor: ink,
          elevation: 0,
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.35,
          ),
          shape: const RoundedRectangleBorder(
            side: BorderSide(color: ink, width: 2),
            borderRadius: BorderRadius.zero,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size(48, 50),
          side: const BorderSide(color: ink, width: 2),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFFFFFDF7),
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: ink, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: ink, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: ink, width: 3),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: Color(0xFFB42318), width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: Color(0xFFB42318), width: 3),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: signal,
        foregroundColor: ink,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: ink, width: 2),
          borderRadius: BorderRadius.zero,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: TextStyle(
          color: paper,
          fontWeight: FontWeight.w700,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      dividerTheme: const DividerThemeData(
        color: ink,
        thickness: 2,
        space: 24,
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: Color(0xFFFFFDF7),
        selectedColor: signal,
        side: BorderSide(color: ink, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        labelStyle: TextStyle(color: ink, fontWeight: FontWeight.w800),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: ink,
          fontSize: 34,
          fontWeight: FontWeight.w900,
          height: 1.05,
          letterSpacing: -1,
        ),
        headlineMedium: TextStyle(
          color: ink,
          fontSize: 26,
          fontWeight: FontWeight.w900,
          height: 1.1,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          color: ink,
          fontSize: 20,
          fontWeight: FontWeight.w900,
        ),
        bodyMedium: TextStyle(color: ink, fontSize: 15, height: 1.4),
        bodySmall: TextStyle(color: muted, fontSize: 13, height: 1.35),
      ),
    );
  }
}
