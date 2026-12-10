import 'package:flutter/material.dart';

/// Palette: sand (60% base), ink (30% text), blue + terracotta (10% accents).
class AppColors {
  static const sand = Color(0xFFF6EFE6);
  static const blue = Color(0xFF0F4C81);
  static const terracotta = Color(0xFFC8553D);
  static const ink = Color(0xFF1D2733);
  static const muted = Color(0xFF6B7785);
  static const success = Color(0xFF2E7D5B);
  static const warning = Color(0xFFB7791F);
}

/// 8-point spacing grid.
class Gap {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
}

class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      primary: AppColors.blue,
      secondary: AppColors.terracotta,
      surface: Colors.white,
    );

    // 4 sizes only: 28 / 18 / 14 / 12.
    const textTheme = TextTheme(
      headlineMedium: TextStyle(
          fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.ink),
      titleMedium: TextStyle(
          fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink),
      bodyMedium: TextStyle(fontSize: 14, color: AppColors.ink),
      bodySmall: TextStyle(fontSize: 12, color: AppColors.muted),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.sand,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.sand,
        foregroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.blue,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
