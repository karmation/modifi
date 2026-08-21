import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'design_tokens.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: DesignTokens.backgroundLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: DesignTokens.accentColor,
        brightness: Brightness.light,
        surface: DesignTokens.surfaceLight,
        onSurface: DesignTokens.textPrimaryLight,
      ),
      textTheme: GoogleFonts.poppinsTextTheme().apply(
        bodyColor: DesignTokens.textPrimaryLight,
        displayColor: DesignTokens.textPrimaryLight,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: DesignTokens.textPrimaryLight,
      ),
      cardTheme: CardTheme(
        elevation: DesignTokens.elevationSubtle,
        shadowColor: Colors.black.withOpacity(0.05),
        shape: RoundedRectangleBorder(borderRadius: DesignTokens.borderMedium),
        color: DesignTokens.surfaceLight,
        margin: EdgeInsets.zero,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: DesignTokens.surfaceLight,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(DesignTokens.radiusLarge)),
        ),
        elevation: DesignTokens.elevationMedium,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: DesignTokens.elevationNone,
          backgroundColor: DesignTokens.accentColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: DesignTokens.borderMedium),
          padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacing24, vertical: DesignTokens.spacing16),
        ),
      ),
      dialogTheme: DialogTheme(
        shape: RoundedRectangleBorder(borderRadius: DesignTokens.borderMedium),
        elevation: DesignTokens.elevationMedium,
        backgroundColor: DesignTokens.surfaceLight,
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: DesignTokens.spacing16, vertical: DesignTokens.spacing8),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: DesignTokens.backgroundDark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: DesignTokens.accentColor,
        brightness: Brightness.dark,
        surface: DesignTokens.surfaceDark,
        onSurface: DesignTokens.textPrimaryDark,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme).apply(
        bodyColor: DesignTokens.textPrimaryDark,
        displayColor: DesignTokens.textPrimaryDark,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: DesignTokens.textPrimaryDark,
      ),
      cardTheme: CardTheme(
        elevation: DesignTokens.elevationSubtle,
        shadowColor: Colors.black.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: DesignTokens.borderMedium),
        color: DesignTokens.surfaceDark,
        margin: EdgeInsets.zero,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: DesignTokens.surfaceDark,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(DesignTokens.radiusLarge)),
        ),
        elevation: DesignTokens.elevationMedium,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: DesignTokens.elevationNone,
          backgroundColor: DesignTokens.accentColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: DesignTokens.borderMedium),
          padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacing24, vertical: DesignTokens.spacing16),
        ),
      ),
      dialogTheme: DialogTheme(
        shape: RoundedRectangleBorder(borderRadius: DesignTokens.borderMedium),
        elevation: DesignTokens.elevationMedium,
        backgroundColor: DesignTokens.surfaceDark,
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: DesignTokens.spacing16, vertical: DesignTokens.spacing8),
      ),
    );
  }
}
