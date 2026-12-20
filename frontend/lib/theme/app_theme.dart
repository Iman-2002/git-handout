import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Builds the app theme around the user's personal [accent] colour.
class AppTheme {
  AppTheme._();

  static ThemeData build(Color accent) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.paper,
      colorScheme: ColorScheme.light(
        primary: accent,
        onPrimary: AppColors.white,
        secondary: accent,
        surface: AppColors.white,
        onSurface: AppColors.carbon,
        error: AppColors.danger,
        outline: AppColors.stone,
        outlineVariant: AppColors.dust,
      ),
    );

    final text = GoogleFonts.outfitTextTheme(base.textTheme).apply(
      bodyColor: AppColors.carbon,
      displayColor: AppColors.carbon,
    );

    return base.copyWith(
      textTheme: text,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.carbon,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.dust, thickness: 1, space: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.carbon,
        contentTextStyle: GoogleFonts.outfit(color: AppColors.white, fontSize: 15),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: GoogleFonts.outfit(color: AppColors.muted, fontSize: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.stone, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accent, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.dust),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.danger, width: 2),
        ),
      ),
    );
  }
}

/// Text styles used across screens (Outfit).
class AppText {
  AppText._();

  static TextStyle get title => GoogleFonts.outfit(fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -0.6, color: AppColors.carbon);
  static TextStyle get heading => GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.carbon);
  static TextStyle get body => GoogleFonts.outfit(fontSize: 16, color: AppColors.carbon);
  static TextStyle get bodyMuted => GoogleFonts.outfit(fontSize: 15, height: 1.45, color: AppColors.muted);
  static TextStyle get label => GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.carbon);
  static TextStyle get hint => GoogleFonts.outfit(fontSize: 13, color: AppColors.muted);
  static TextStyle get overline => GoogleFonts.outfit(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
        color: AppColors.muted,
      );
}
