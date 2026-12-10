import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';

/// Tema dari DESIGN.md Clearday: Figtree untuk heading, Inter untuk body.
/// Light-only karena Clearday adalah identitas near-white.
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.surface,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        error: AppColors.error,
        onError: AppColors.onPrimary,
      ),
    );

    final interText = GoogleFonts.interTextTheme(base.textTheme);

    return base.copyWith(
      textTheme: interText.copyWith(
        displayLarge: GoogleFonts.figtree(
          fontSize: AppSizes.fontHeadline,
          fontWeight: FontWeight.w500,
          color: AppColors.onSurface,
          letterSpacing: -0.025,
        ),
        headlineMedium: GoogleFonts.figtree(
          fontSize: 28,
          fontWeight: FontWeight.w500,
          color: AppColors.onSurface,
        ),
        titleLarge: GoogleFonts.figtree(
          fontSize: AppSizes.fontTitle,
          fontWeight: FontWeight.w500,
          color: AppColors.onSurface,
        ),
        bodyLarge: interText.bodyLarge?.copyWith(
          fontSize: AppSizes.fontBodyLg,
          color: AppColors.onSurface,
        ),
        bodyMedium: interText.bodyMedium?.copyWith(
          fontSize: AppSizes.fontBody,
          color: AppColors.onSurface,
        ),
        bodySmall: interText.bodySmall?.copyWith(
          fontSize: AppSizes.fontCaption,
          color: AppColors.onSurfaceVariant,
        ),
        labelLarge: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.onSurface,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          minimumSize: const Size(120, AppSizes.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.onSurface,
          side: const BorderSide(color: AppColors.hairline),
          minimumSize: const Size(120, AppSizes.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          side: const BorderSide(color: AppColors.hairline),
        ),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.figtree(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          color: AppColors.onSurface,
        ),
      ),
    );
  }
}
