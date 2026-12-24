import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// The balance, with this month's income and spending underneath.
class BalanceSummaryCard extends StatelessWidget {
  const BalanceSummaryCard({
    super.key,
    required this.totalBalance,
    required this.totalIncome,
    required this.totalExpense,
    required this.currency,
  });

  final double totalBalance;
  final double totalIncome;
  final double totalExpense;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.kam;

    return AppCard(
      strong: true,
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.totalBalance,
            style: AppTextStyles.labelLarge.copyWith(color: p.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                CurrencyFormatter.format(totalBalance, currencyCode: currency),
                textDirection: TextDirection.ltr,
                style: AppTextStyles.balanceAmount.copyWith(
                  color: p.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: _MonthFigure(
                  label: l10n.income,
                  amount: totalIncome,
                  currency: currency,
                  icon: Icons.south_west_rounded,
                  color: p.income,
                  background: p.incomeSoft,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _MonthFigure(
                  label: l10n.expenses,
                  amount: totalExpense,
                  currency: currency,
                  icon: Icons.north_east_rounded,
                  color: p.expense,
                  background: p.expenseSoft,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthFigure extends StatelessWidget {
  const _MonthFigure({
    required this.label,
    required this.amount,
    required this.currency,
    required this.icon,
    required this.color,
    required this.background,
  });

  final String label;
  final double amount;
  final String currency;
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(color: background, shape: BoxShape.circle),
          child: Icon(icon, size: 17, color: color),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelMedium.copyWith(
                  color: p.textSecondary,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  CurrencyFormatter.format(
                    amount,
                    currencyCode: currency,
                    compact: amount >= 1000000,
                  ),
                  textDirection: TextDirection.ltr,
                  style: AppTextStyles.amount.copyWith(color: p.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
