import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App color palette constants based on the Warm Editorial specifications.
class AppColors {
  AppColors._();

  static const Color cream = Color(0xFFFAF6F0);
  static const Color warmWhite = Color(0xFFFDF9F4);
  static const Color sand = Color(0xFFE8DDD0);
  static const Color tan = Color(0xFFC9B99E);
  static const Color terracotta = Color(0xFFC4724A);
  static const Color rust = Color(0xFFA85535);
  static const Color brown = Color(0xFF5C3D2E);
  static const Color dark = Color(0xFF2A1F17);
  static const Color text = Color(0xFF3D2B1F);
  static const Color textLight = Color(0xFF7A5C4A);
  static const Color ink = Color(0xFF1A110A);
}

/// App typography definitions leveraging Google Fonts.
/// - Playfair Display for headings and display texts (italicized for brand moments).
/// - Lora for standard body and prose text.
/// - DM Mono for labels, technical details, UI/actions, and uppercase text.
class AppTypography {
  AppTypography._();

  // Primary Brand Typeface
  static TextStyle display(double size, {Color? color, FontWeight? weight, FontStyle? style}) =>
      GoogleFonts.playfairDisplay(
        fontSize: size,
        color: color ?? AppColors.text,
        fontWeight: weight ?? FontWeight.normal,
        fontStyle: style,
      );

  // Body and Prose Typeface
  static TextStyle body(double size, {Color? color, FontWeight? weight, FontStyle? style, double? height}) =>
      GoogleFonts.lora(
        fontSize: size,
        color: color ?? AppColors.text,
        fontWeight: weight ?? FontWeight.normal,
        fontStyle: style,
        height: height ?? 1.4,
      );

  // UI labels and metadata Typeface
  static TextStyle label(double size, {Color? color, FontWeight? weight, double? letterSpacing}) =>
      GoogleFonts.dmMono(
        fontSize: size,
        color: color ?? AppColors.textLight,
        fontWeight: weight ?? FontWeight.normal,
        letterSpacing: letterSpacing ?? 0.8,
      );
}

/// Unified Theme Configuration
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.cream,
      brightness: Brightness.light,
      
      // Color Scheme
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.terracotta,
        onPrimary: AppColors.warmWhite,
        secondary: AppColors.rust,
        onSecondary: AppColors.warmWhite,
        error: Colors.redAccent,
        onError: Colors.white,
        surface: AppColors.warmWhite,
        onSurface: AppColors.text,
        surfaceContainerHighest: AppColors.sand,
        outline: AppColors.tan,
        shadow: AppColors.dark,
      ),

      // Typographic Hierarchy
      textTheme: TextTheme(
        // Display - Playfair Display
        displayLarge: GoogleFonts.playfairDisplay(
          fontSize: 57,
          fontWeight: FontWeight.bold,
          color: AppColors.ink,
        ),
        displayMedium: GoogleFonts.playfairDisplay(
          fontSize: 45,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
        displaySmall: GoogleFonts.playfairDisplay(
          fontSize: 36,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),

        // Headline - Playfair Display
        headlineLarge: GoogleFonts.playfairDisplay(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
        headlineMedium: GoogleFonts.playfairDisplay(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
        headlineSmall: GoogleFonts.playfairDisplay(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),

        // Title - Playfair Display
        titleLarge: GoogleFonts.playfairDisplay(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
        titleMedium: GoogleFonts.playfairDisplay(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.text,
        ),
        titleSmall: GoogleFonts.playfairDisplay(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.textLight,
        ),

        // Body - Lora
        bodyLarge: GoogleFonts.lora(
          fontSize: 16,
          fontWeight: FontWeight.normal,
          color: AppColors.text,
          height: 1.5,
        ),
        bodyMedium: GoogleFonts.lora(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: AppColors.text,
          height: 1.4,
        ),
        bodySmall: GoogleFonts.lora(
          fontSize: 12,
          fontWeight: FontWeight.normal,
          color: AppColors.textLight,
          height: 1.3,
        ),

        // Labels / UI - DM Mono
        labelLarge: GoogleFonts.dmMono(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.textLight,
          letterSpacing: 1.2,
        ),
        labelMedium: GoogleFonts.dmMono(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.textLight,
          letterSpacing: 1.0,
        ),
        labelSmall: GoogleFonts.dmMono(
          fontSize: 11,
          fontWeight: FontWeight.w400,
          color: AppColors.textLight,
          letterSpacing: 0.8,
        ),
      ),

      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cream,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.text, size: 20),
        titleTextStyle: GoogleFonts.playfairDisplay(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          fontStyle: FontStyle.italic,
          color: AppColors.ink,
        ),
      ),

      // Floating Action Button Theme
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.terracotta,
        foregroundColor: AppColors.warmWhite,
        elevation: 2,
        hoverElevation: 4,
        shape: CircleBorder(),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: AppColors.warmWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppColors.sand, width: 1.2),
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.terracotta,
          foregroundColor: AppColors.warmWhite,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.dmMono(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.text,
          side: const BorderSide(color: AppColors.tan, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.dmMono(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.terracotta,
          textStyle: GoogleFonts.dmMono(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),

      // Dialogs and Sheets
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.cream,
        modalBackgroundColor: AppColors.cream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
    );
  }
}
