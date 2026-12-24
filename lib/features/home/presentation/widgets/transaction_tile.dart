import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../categories/presentation/widgets/category_display.dart';
import '../../../transactions/data/models/transaction_model.dart';
import '../../../transactions/presentation/transaction_actions.dart';

/// One transaction in a list. Tap to edit; swipe or long-press to delete.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.currency = 'EGP',
  });

  final TransactionModel transaction;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    final locale = Localizations.localeOf(context).languageCode;
    final isIncome = transaction.kind.isIncome;
    final amount = CurrencyFormatter.format(
      transaction.amount,
      currencyCode: currency,
    );
    final category = transaction.categoryName;
    final when =
        '${DateFormatter.formatRelative(transaction.date, locale: locale)} · '
        '${DateFormatter.formatTime(transaction.date, locale: locale)}';

    return Dismissible(
      key: ValueKey(transaction.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => deleteTransactionWithUndo(context, transaction),
      background: Container(
        color: p.expenseSoft,
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Icon(Icons.delete_outline_rounded, color: p.expense),
      ),
      child: InkWell(
        onTap: () =>
            context.push(AppRoutes.editTransaction, extra: transaction.id),
        onLongPress: () => deleteTransactionWithUndo(context, transaction),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              CategoryAvatar(
                icon: transaction.categoryIcon,
                colorValue: transaction.categoryColor,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      category == null || category == transaction.title
                          ? when
                          : '$category · $when',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: p.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                '${isIncome ? '+' : '−'}$amount',
                textDirection: TextDirection.ltr,
                style: AppTextStyles.amount.copyWith(
                  color: isIncome ? p.income : p.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
