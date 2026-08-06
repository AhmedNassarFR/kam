import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../transactions/data/models/transaction_model.dart';
import 'transaction_tile.dart';

/// Recent Transactions list wrapper.
/// Shows up to 15 items, redirects to Reports/Filter when 'Show All' is clicked.
class RecentTransactionList extends StatelessWidget {
  const RecentTransactionList({
    super.key,
    required this.transactions,
    required this.isLoading,
  });

  final List<TransactionModel> transactions;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    if (isLoading) {
      return Column(
        children: List.generate(
          5,
          (index) => Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: ShimmerBox(
              width: double.infinity,
              height: 60,
              borderRadius: AppRadius.card,
            ),
          ),
        ),
      );
    }

    if (transactions.isEmpty) {
      return AppEmptyState(
        icon: Icons.receipt_long_rounded,
        title: localizations.noTransactions,
        subtitle: localizations.noTransactionsDesc,
        action: OutlinedButton.icon(
          onPressed: () => context.push(AppRoutes.addExpense),
          icon: const Icon(Icons.add, size: 16),
          label: Text(localizations.recordFirstTransaction),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // ── Header (RTL) ───────────────────────────────────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () => context.go(AppRoutes.reports),
              child: Text(
                localizations.showAll,
                style: AppTextStyles.labelMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              localizations.recentTransactions,
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        // ── Card Container ────────────────────────────────────────────────
        AppCard(
          padding: EdgeInsets.zero,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: transactions.length,
            separatorBuilder: (context, index) => Divider(
              color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
              height: 1,
              indent: AppSpacing.md,
              endIndent: AppSpacing.md,
            ),
            itemBuilder: (context, index) {
              final tx = transactions[index];
              return TransactionTile(
                transaction: tx,
                onTap: () => context.push(
                  AppRoutes.editTransaction,
                  extra: tx.id,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
