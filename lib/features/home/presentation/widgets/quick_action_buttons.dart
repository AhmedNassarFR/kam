import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/generated/app_localizations.dart';

class QuickActionButtons extends StatelessWidget {
  const QuickActionButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: AppButton(
            label: l10n.newExpense,
            icon: Icons.remove_rounded,
            onPressed: () => context.push(AppRoutes.addExpense),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: AppButton(
            label: l10n.newIncome,
            icon: Icons.add_rounded,
            variant: AppButtonVariant.secondary,
            onPressed: () => context.push(AppRoutes.addIncome),
          ),
        ),
      ],
    );
  }
}
