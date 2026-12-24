import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/di/injection.dart';
import '../../../core/sync/sync_queue_helper.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/models/transaction_model.dart';
import '../domain/repositories/i_transaction_repository.dart';

/// Asks, deletes, and leaves a snackbar that can put the transaction back.
/// Returns whether it was deleted.
Future<bool> deleteTransactionWithUndo(
  BuildContext context,
  TransactionModel transaction,
) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);

  final confirmed = await confirmDestructive(
    context,
    title: l10n.deleteTransaction,
    message: l10n.deleteTransactionConfirm,
  );
  if (!confirmed) return false;

  final repo = getIt<ITransactionRepository>();
  await repo.delete(transaction.id);
  await SyncQueueHelper.queueDelete(
    collection: AppConstants.transactionsCollection,
    documentId: transaction.id,
  );

  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.transactionDeleted),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () async {
            final restored = await repo.update(transaction);
            await SyncQueueHelper.queue(
              operation: SyncOperation.update,
              collection: AppConstants.transactionsCollection,
              documentId: restored.id,
              payload: restored.toJson(),
            );
          },
        ),
      ),
    );
  return true;
}
