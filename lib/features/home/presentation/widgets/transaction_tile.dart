import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/utils/icon_resolver.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../transactions/data/models/transaction_model.dart';

/// Single item renderer for a transaction, styled to look premium.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
  });

  final TransactionModel transaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final currentLocale = Localizations.localeOf(context).languageCode;

    // Dynamically retrieve Icon
    final iconData = IconResolver.fromCodePointString(transaction.categoryIcon);

    // Dynamically retrieve Color
    final colorValue = transaction.categoryColor ?? 0xFF6C63FF;
    final categoryColor = Color(colorValue);

    final isIncome = !transaction.kind.isExpense;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.card,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            // ── Amount (Left) ────────────────────────────────────────────────
            Text(
              isIncome
                  ? '${CurrencyFormatter.format(transaction.amount, showSymbol: false)}+'
                  : '${CurrencyFormatter.format(transaction.amount, showSymbol: false)}-',
              style: AppTextStyles.titleMedium.copyWith(
                color: isIncome ? AppColors.income : AppColors.expense,
                fontWeight: FontWeight.w700,
              ),
              textDirection: TextDirection.ltr,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              localizations.currencySymbol,
              style: AppTextStyles.bodySmall.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),

            const Spacer(),

            // ── Title & Time (Right) ─────────────────────────────────────────
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    transaction.title,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
                  const SizedBox(height: AppSpacing.xs2),
                  Text(
                    '${DateFormatter.formatRelative(transaction.date, locale: currentLocale)}, ${DateFormatter.formatTime(transaction.date, locale: currentLocale)}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),

            // ── Category Icon Circle ──────────────────────────────────────────
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: categoryColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  iconData,
                  color: categoryColor,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
