import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/spacing.dart';
import '../theme/text_styles.dart';
import 'app_button.dart';
import 'app_header.dart';

Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: builder,
  );
}

/// Body of a bottom sheet: close on the leading side, title, and — for sheets
/// that add or change something — a confirm check on the trailing side that
/// stays disabled until [onConfirm] is given.
class AppSheet extends StatelessWidget {
  const AppSheet({
    super.key,
    required this.title,
    required this.child,
    this.hasConfirm = false,
    this.onConfirm,
    this.confirmTooltip,
  });

  final String title;
  final Widget child;
  final bool hasConfirm;
  final VoidCallback? onConfirm;
  final String? confirmTooltip;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.only(top: AppSpacing.sm),
            decoration: ShapeDecoration(
              color: p.border,
              shape: const StadiumBorder(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                AppIconButton(
                  icon: Icons.close_rounded,
                  tooltip: l10n.cancel,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: p.textPrimary,
                    ),
                  ),
                ),
                if (hasConfirm)
                  AppIconButton(
                    icon: Icons.check_rounded,
                    tooltip: confirmTooltip ?? l10n.save,
                    filled: true,
                    onPressed: onConfirm,
                  ),
              ],
            ),
          ),
          Flexible(child: child),
        ],
      ),
    );
  }
}

/// Asks before something is deleted. Resolves to true only on the red button.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  IconData icon = Icons.delete_outline_rounded,
}) async {
  final result = await showAppSheet<bool>(
    context,
    builder: (context) {
      final p = context.kam;
      final l10n = AppLocalizations.of(context)!;
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xl2,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: p.expenseSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: p.expense, size: 26),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineSmall.copyWith(color: p.textPrimary),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: p.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xl2),
            AppButton(
              label: confirmLabel ?? l10n.delete,
              variant: AppButtonVariant.danger,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.cancel,
              variant: AppButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      );
    },
  );
  return result ?? false;
}
