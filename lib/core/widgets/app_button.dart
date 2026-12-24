import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/spacing.dart';
import '../theme/text_styles.dart';

enum AppButtonVariant { primary, secondary, danger }

/// Pill button. Primary is the text colour inverted, as on the splash.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.isFullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    final (background, foreground, border) = switch (variant) {
      AppButtonVariant.primary => (p.textPrimary, p.bg, Colors.transparent),
      AppButtonVariant.secondary => (p.glass, p.textPrimary, p.glassBorder),
      AppButtonVariant.danger => (p.expenseSoft, p.expense, Colors.transparent),
    };
    final enabled = onPressed != null && !isLoading;

    return Opacity(
      opacity: onPressed == null ? 0.4 : 1,
      child: Material(
        color: background,
        shape: StadiumBorder(side: BorderSide(color: border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          child: Container(
            height: AppSpacing.buttonHeight,
            width: isFullWidth ? double.infinity : null,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            alignment: isFullWidth ? Alignment.center : null,
            child: isLoading
                ? SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: foreground,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(
                          icon,
                          size: AppSpacing.iconSizeSm,
                          color: foreground,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.buttonText.copyWith(
                            color: foreground,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
