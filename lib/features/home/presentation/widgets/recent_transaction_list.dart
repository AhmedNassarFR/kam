import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../transactions/data/models/transaction_model.dart';
import 'transaction_tile.dart';

class RecentTransactionList extends StatelessWidget {
  const RecentTransactionList({
    super.key,
    required this.transactions,
    required this.isLoading,
    required this.currency,
  });

  final List<TransactionModel> transactions;
  final bool isLoading;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: AppSpacing.xl2),
        child: SkeletonBox(height: 260),
      );
    }

    if (transactions.isEmpty) {
      return AppEmptyState(
        icon: Icons.receipt_long_rounded,
        title: l10n.noTransactions,
        subtitle: l10n.noTransactionsDesc,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(
          l10n.recentTransactions,
          trailing: TextButton(
            onPressed: () => context.go(AppRoutes.reports),
            child: Text(l10n.showAll),
          ),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < transactions.length; i++) ...[
                if (i > 0)
                  Divider(
                    indent: 72,
                    endIndent: AppSpacing.lg,
                    color: context.kam.divider,
                  ),
                TransactionTile(
                  transaction: transactions[i],
                  currency: currency,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
