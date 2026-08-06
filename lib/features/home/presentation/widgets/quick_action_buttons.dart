import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/router/app_router.dart';

/// Quick Action Buttons for adding Income and Expense.
class QuickActionButtons extends StatelessWidget {
  const QuickActionButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Row(
      children: [
        // ── Add Income (Green) ──────────────────────────────────────────────
        Expanded(
          child: InkWell(
            onTap: () => context.push(AppRoutes.addIncome),
            borderRadius: AppRadius.button,
            child: Container(
              height: AppSpacing.inputHeight,
              decoration: BoxDecoration(
                color: AppColors.income,
                borderRadius: AppRadius.button,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.income.withValues(alpha: 0.25),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_circle_outline_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    localizations.newIncome,
                    style: AppTextStyles.buttonText.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),

        // ── Add Expense (Red/Coral) ─────────────────────────────────────────
        Expanded(
          child: InkWell(
            onTap: () => context.push(AppRoutes.addExpense),
            borderRadius: AppRadius.button,
            child: Container(
              height: AppSpacing.inputHeight,
              decoration: BoxDecoration(
                color: AppColors.expense,
                borderRadius: AppRadius.button,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.expense.withValues(alpha: 0.25),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.remove_circle_outline_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    localizations.newExpense,
                    style: AppTextStyles.buttonText.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
