import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App color scheme - migrated from React theme.js
class AppColors {
  // Background & Text
  static const Color background = Color(0xFFF8F2EF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color text = Color(0xFF222222);
  static const Color textSecondary = Color(0xAA222222);
  static const Color textMuted = Color(0x66222222);

  // Income colors (น้ำตาล)
  static const Color income = Color(0xFF7A5D52);
  static const Color incomeText = Color(0xFF7C503D);
  static const Color incomeSurface = Color(0xFFEFE6E3);

  // Expense colors (ฟ้า)
  static const Color expense = Color(0xFF1078A4);
  static const Color expenseText = Color(0xFF006895);
  static const Color expenseSurface = Color(0xFFE3F0F5);

  // Allowance colors (เขียว)
  static const Color allowance = Color(0xFF16AD82);
  static const Color allowanceText = Color(0xFF00956B);
  static const Color allowanceSurface = Color(0xFFE3F5EF);

  // Tax colors (แดง)
  static const Color tax = Color(0xFFF7353B);
  static const Color taxText = Color(0xFFDA0910);
  static const Color taxSurface = Color(0xFFFDE8E8);
}

/// App theme configuration with Material 3
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.income,
        brightness: Brightness.light,
        surface: AppColors.background,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: GoogleFonts.baiJamjureeTextTheme().copyWith(
        displayLarge: GoogleFonts.baiJamjuree(
          fontSize: 48,
          fontWeight: FontWeight.bold,
          color: AppColors.text,
        ),
        displayMedium: GoogleFonts.baiJamjuree(
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: AppColors.text,
        ),
        headlineLarge: GoogleFonts.baiJamjuree(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: AppColors.text,
        ),
        headlineMedium: GoogleFonts.baiJamjuree(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
        titleLarge: GoogleFonts.baiJamjuree(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
        bodyLarge: GoogleFonts.baiJamjuree(
          fontSize: 16,
          color: AppColors.text,
        ),
        bodyMedium: GoogleFonts.baiJamjuree(
          fontSize: 14,
          color: AppColors.textSecondary,
        ),
        labelLarge: GoogleFonts.baiJamjuree(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.income,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.baiJamjuree(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.income,
        inactiveTrackColor: AppColors.income.withValues(alpha: 0.2),
        thumbColor: AppColors.income,
        overlayColor: AppColors.income.withValues(alpha: 0.2),
        trackHeight: 8,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.textMuted),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.textMuted),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.income, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  /// Animation duration for transitions
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration chartAnimationDuration = Duration(milliseconds: 500);
}
