import 'package:flutter/material.dart';

class DesignTokens {
  // Spacing Scale
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
  static const double spacing48 = 48.0;
  static const double spacing64 = 64.0;

  // Corner Radii
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 16.0;
  static const double radiusLarge = 24.0;

  static final BorderRadius borderSmall = BorderRadius.circular(radiusSmall);
  static final BorderRadius borderMedium = BorderRadius.circular(radiusMedium);
  static final BorderRadius borderLarge = BorderRadius.circular(radiusLarge);

  // Elevation
  static const double elevationNone = 0.0;
  static const double elevationSubtle = 2.0;
  static const double elevationMedium = 6.0;

  // Main Action Accent (Single color app-wide)
  static const Color accentColor = Color(0xFF4F46E5); 

  // Tool Category Palette (Fixed pastel colors for icons)
  static const Color toolTeal = Color(0xFF2DD4BF);
  static const Color toolOrange = Color(0xFFFB923C);
  static const Color toolPurple = Color(0xFFA78BFA);
  static const Color toolGreen = Color(0xFF4ADE80);
  static const Color toolYellow = Color(0xFFFBBF24);
  static const Color toolPink = Color(0xFFF472B6);
  static const Color toolBlue = Color(0xFF60A5FA);
  static const Color toolRed = Color(0xFFF87171);
  
  static const Color backgroundLight = Color(0xFFF9FAFB);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  
  static const Color backgroundDark = Color(0xFF111827);
  static const Color surfaceDark = Color(0xFF1F2937);

  static const Color textPrimaryLight = Color(0xFF111827);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  
  static const Color textPrimaryDark = Color(0xFFF9FAFB);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);
}
