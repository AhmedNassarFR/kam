import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Dark [ColorScheme] for KAM — the primary theme.
final ColorScheme darkColorScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: AppColors.primary,
  onPrimary: Colors.white,
  primaryContainer: AppColors.primaryAlpha20,
  onPrimaryContainer: AppColors.primaryLight,
  secondary: AppColors.secondary,
  onSecondary: Colors.white,
  secondaryContainer: AppColors.incomeAlpha15,
  onSecondaryContainer: AppColors.secondaryLight,
  tertiary: AppColors.savings,
  onTertiary: AppColors.darkBackground,
  tertiaryContainer: const Color(0x26FFB443),
  onTertiaryContainer: AppColors.savings,
  error: AppColors.error,
  onError: Colors.white,
  errorContainer: AppColors.expenseAlpha15,
  onErrorContainer: AppColors.error,
  surface: AppColors.darkSurface,
  onSurface: AppColors.darkTextPrimary,
  onSurfaceVariant: AppColors.darkTextSecondary,
  outline: AppColors.darkBorder,
  outlineVariant: AppColors.darkBorderLight,
  shadow: Colors.black,
  scrim: Colors.black,
  inverseSurface: AppColors.lightSurface,
  onInverseSurface: AppColors.lightTextPrimary,
  inversePrimary: AppColors.primaryDark,
  surfaceTint: AppColors.primary,
);
