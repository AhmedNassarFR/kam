import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Light [ColorScheme] for KAM.
final ColorScheme lightColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: AppColors.primary,
  onPrimary: Colors.white,
  primaryContainer: AppColors.primaryAlpha12,
  onPrimaryContainer: AppColors.primaryDark,
  secondary: AppColors.secondaryDark,
  onSecondary: Colors.white,
  secondaryContainer: const Color(0xFFCCF7EF),
  onSecondaryContainer: AppColors.secondaryDark,
  tertiary: AppColors.savings,
  onTertiary: Colors.white,
  tertiaryContainer: const Color(0xFFFFEDD0),
  onTertiaryContainer: const Color(0xFF7A4F00),
  error: AppColors.error,
  onError: Colors.white,
  errorContainer: const Color(0xFFFFDAE0),
  onErrorContainer: const Color(0xFF8C001A),
  surface: AppColors.lightSurface,
  onSurface: AppColors.lightTextPrimary,
  onSurfaceVariant: AppColors.lightTextSecondary,
  outline: AppColors.lightBorder,
  outlineVariant: AppColors.lightBorderLight,
  shadow: Colors.black,
  scrim: Colors.black,
  inverseSurface: AppColors.darkSurface,
  onInverseSurface: AppColors.darkTextPrimary,
  inversePrimary: AppColors.primaryLight,
  surfaceTint: AppColors.primary,
);
