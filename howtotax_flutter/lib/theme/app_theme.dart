import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App color scheme - ธีมขาวครีม Minimal เป็นมิตร
class AppColors {
  // Background & Surface
  static const Color background = Color(0xFFFFFBF5); // ครีมอ่อน
  static const Color surface = Color(0xFFFFFFFF);    // ขาว
  static const Color surfaceVariant = Color(0xFFF8F4EE); // ครีมอ่อนมาก
  
  // Text
  static const Color text = Color(0xFF2D2A26);         // น้ำตาลเข้ม
  static const Color textSecondary = Color(0xFF6B6560); // เทาน้ำตาล
  static const Color textMuted = Color(0xFFB0A99F);     // เทาอ่อน

  // Primary (น้ำตาลอุ่น)
  static const Color primary = Color(0xFF8B7355);
  static const Color primaryLight = Color(0xFFD4C4B0);
  static const Color primaryDark = Color(0xFF5C4A36);
  
  // Income colors (เขียวมิ้นต์)
  static const Color income = Color(0xFF4A9B7F);
  static const Color incomeText = Color(0xFF2D7A5E);
  static const Color incomeSurface = Color(0xFFE8F5EF);

  // Expense colors (ฟ้าเทา)
  static const Color expense = Color(0xFF6B8FA3);
  static const Color expenseText = Color(0xFF4A7085);
  static const Color expenseSurface = Color(0xFFEDF3F7);

  // Allowance colors (ม่วงอ่อน)
  static const Color allowance = Color(0xFF9B7AA0);
  static const Color allowanceText = Color(0xFF7A5A80);
  static const Color allowanceSurface = Color(0xFFF5EEF6);

  // Tax colors (แดงอ่อน)
  static const Color tax = Color(0xFFD4726A);
  static const Color taxText = Color(0xFFB54A42);
  static const Color taxSurface = Color(0xFFFDF0EF);
  
  // Semantic
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
}

/// App theme configuration with Material 3
/// สไตล์ Minimal เป็นมิตร
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        surface: AppColors.background,
        primary: AppColors.primary,
        secondary: AppColors.income,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.background,
      
      // Typography - ใช้ฟอนต์ไทยที่อ่านง่าย
      textTheme: GoogleFonts.promptTextTheme().copyWith(
        displayLarge: GoogleFonts.prompt(
          fontSize: 48,
          fontWeight: FontWeight.bold,
          color: AppColors.text,
        ),
        displayMedium: GoogleFonts.prompt(
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: AppColors.text,
        ),
        headlineLarge: GoogleFonts.prompt(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: AppColors.text,
        ),
        headlineMedium: GoogleFonts.prompt(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
        titleLarge: GoogleFonts.prompt(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
        titleMedium: GoogleFonts.prompt(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
        bodyLarge: GoogleFonts.prompt(
          fontSize: 16,
          color: AppColors.text,
          height: 1.5,
        ),
        bodyMedium: GoogleFonts.prompt(
          fontSize: 14,
          color: AppColors.textSecondary,
          height: 1.4,
        ),
        bodySmall: GoogleFonts.prompt(
          fontSize: 12,
          color: AppColors.textMuted,
        ),
        labelLarge: GoogleFonts.prompt(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
        labelMedium: GoogleFonts.prompt(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
      ),
      
      // AppBar - minimal สะอาด
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.prompt(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
      ),
      
      // Cards - มุมโค้งนุ่มนวล
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.primaryLight.withValues(alpha: 0.3)),
        ),
        margin: const EdgeInsets.symmetric(vertical: 8),
      ),
      
      // Buttons - เรียบง่าย
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.prompt(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: BorderSide(color: AppColors.primary.withValues(alpha: 0.5)),
          textStyle: GoogleFonts.prompt(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: GoogleFonts.prompt(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      // Slider - สวยนุ่มนวล
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.primary,
        inactiveTrackColor: AppColors.primaryLight.withValues(alpha: 0.4),
        thumbColor: AppColors.surface,
        overlayColor: AppColors.primary.withValues(alpha: 0.15),
        trackHeight: 10,
        thumbShape: const RoundSliderThumbShape(
          enabledThumbRadius: 14,
          elevation: 3,
        ),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
      ),
      
      // Input fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.primaryLight.withValues(alpha: 0.5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.primaryLight.withValues(alpha: 0.5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        hintStyle: GoogleFonts.prompt(color: AppColors.textMuted),
      ),
      
      // Bottom Navigation
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      
      // Floating Action Button
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      
      // Dialog
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      
      // Divider
      dividerTheme: DividerThemeData(
        color: AppColors.primaryLight.withValues(alpha: 0.3),
        thickness: 1,
      ),
    );
  }

  /// Animation durations
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration chartAnimationDuration = Duration(milliseconds: 600);
  static const Duration pageTransitionDuration = Duration(milliseconds: 400);
  
  /// Design constants
  static const double borderRadius = 16.0;
  static const double cardBorderRadius = 20.0;
  static const double spacing = 16.0;
  static const double paddingHorizontal = 20.0;
}
