import 'package:flutter/material.dart';

class AppColors {
  // Primary - Olive Green
  static const primary = Color(0xFF50662B);
  static const onPrimary = Color(0xFFF0FFCF);
  static const primaryContainer = Color(0xFFD2ECA2);
  static const onPrimaryContainer = Color(0xFF43581F);
  static const primaryDim = Color(0xFF455A20);
  static const primaryFixed = Color(0xFFD2ECA2);
  static const primaryFixedDim = Color(0xFFC4DE95);

  // Secondary - Lime Green
  static const secondary = Color(0xFF4A6800);
  static const onSecondary = Color(0xFFF0FFCE);
  static const secondaryContainer = Color(0xFFC8F17A);
  static const onSecondaryContainer = Color(0xFF3F5A00);

  // Tertiary - Teal
  static const tertiary = Color(0xFF26686A);
  static const onTertiary = Color(0xFFE1FFFF);
  static const tertiaryContainer = Color(0xFFB6F7F8);
  static const onTertiaryContainer = Color(0xFF1A6062);

  // Surface & Background
  static const surface = Color(0xFFFBF9F2);
  static const surfaceBright = Color(0xFFFBF9F2);
  static const surfaceDim = Color(0xFFDBDBCF);
  static const background = Color(0xFFFBF9F2);
  static const onBackground = Color(0xFF32332B);
  static const onSurface = Color(0xFF32332B);
  static const onSurfaceVariant = Color(0xFF5F6057);

  // Surface Containers
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFF5F4EB);
  static const surfaceContainer = Color(0xFFEFEEE4);
  static const surfaceContainerHigh = Color(0xFFE9E9DE);
  static const surfaceContainerHighest = Color(0xFFE3E3D7);
  static const surfaceVariant = Color(0xFFE3E3D7);

  // Outline
  static const outline = Color(0xFF7A7B72);
  static const outlineVariant = Color(0xFFB2B3A8);

  // Error
  static const error = Color(0xFFA73B21);
  static const onError = Color(0xFFFFF7F6);
  static const errorContainer = Color(0xFFFD795A);

  // Inverse
  static const inverseSurface = Color(0xFF0E0F0B);
  static const inversePrimary = Color(0xFFE0FBAF);
  static const inverseOnSurface = Color(0xFF9E9D97);
}

class AppTextStyles {
  static const String headlineFont = 'Manrope';
  static const String bodyFont = 'PlusJakartaSans';

  static TextStyle headline1(BuildContext context) => TextStyle(
        fontFamily: headlineFont,
        fontSize: 36,
        fontWeight: FontWeight.w800,
        color: AppColors.onSurface,
        letterSpacing: -0.5,
        height: 1.1,
      );

  static TextStyle headline2(BuildContext context) => TextStyle(
        fontFamily: headlineFont,
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: AppColors.onSurface,
        letterSpacing: -0.3,
      );

  static TextStyle headline3(BuildContext context) => TextStyle(
        fontFamily: headlineFont,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
      );

  static TextStyle body1(BuildContext context) => const TextStyle(
        fontFamily: bodyFont,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.onSurface,
        height: 1.6,
      );

  static TextStyle body2(BuildContext context) => const TextStyle(
        fontFamily: bodyFont,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.onSurfaceVariant,
        height: 1.5,
      );

  static TextStyle label(BuildContext context) => const TextStyle(
        fontFamily: bodyFont,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurfaceVariant,
        letterSpacing: 0.5,
      );
}
