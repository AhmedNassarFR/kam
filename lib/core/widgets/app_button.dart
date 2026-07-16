import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/radius.dart';
import '../theme/shadows.dart';
import '../theme/spacing.dart';
import '../theme/text_styles.dart';

/// Reusable primary action button for KAM.
///
/// Supports: primary, secondary (outlined), ghost (text), and danger variants.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.isFullWidth = true,
    this.height = AppSpacing.inputHeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool isFullWidth;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;

    Widget child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _foregroundColor,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppSpacing.iconSizeSm, color: _foregroundColor),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(
                label,
                style: AppTextStyles.buttonText.copyWith(
                  color: _foregroundColor,
                ),
              ),
            ],
          );

    Widget button;
    switch (variant) {
      case AppButtonVariant.primary:
        button = Container(
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDisabled
                  ? [Colors.grey.shade700, Colors.grey.shade800]
                  : AppColors.primaryGradient,
            ),
            borderRadius: AppRadius.button,
            boxShadow: isDisabled ? [] : AppShadows.primaryGlow,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isDisabled ? null : onPressed,
              borderRadius: AppRadius.button,
              child: Center(child: child),
            ),
          ),
        );
      case AppButtonVariant.secondary:
        button = SizedBox(
          height: height,
          child: OutlinedButton(
            onPressed: isDisabled ? null : onPressed,
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                color: isDisabled ? Colors.grey : AppColors.primary,
              ),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
            ),
            child: child,
          ),
        );
      case AppButtonVariant.ghost:
        button = SizedBox(
          height: height,
          child: TextButton(
            onPressed: isDisabled ? null : onPressed,
            child: child,
          ),
        );
      case AppButtonVariant.danger:
        button = Container(
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDisabled
                  ? [Colors.grey.shade700, Colors.grey.shade800]
                  : AppColors.expenseGradient,
            ),
            borderRadius: AppRadius.button,
            boxShadow: isDisabled ? [] : AppShadows.expenseGlow,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isDisabled ? null : onPressed,
              borderRadius: AppRadius.button,
              child: Center(child: child),
            ),
          ),
        );
    }

    return isFullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }

  Color get _foregroundColor {
    switch (variant) {
      case AppButtonVariant.primary:
      case AppButtonVariant.danger:
        return Colors.white;
      case AppButtonVariant.secondary:
      case AppButtonVariant.ghost:
        return AppColors.primary;
    }
  }
}

enum AppButtonVariant { primary, secondary, ghost, danger }
