import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/di/injection.dart';
import '../../../core/sync/sync_queue_helper.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/models/category_model.dart';
import '../domain/repositories/i_category_repository.dart';
import 'widgets/category_display.dart';

/// Asks, deletes, and leaves a snackbar that can put the category back.
/// Built-in categories can't be deleted; the user is told so instead.
Future<bool> deleteCategoryWithUndo(
  BuildContext context,
  CategoryModel category,
) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);

  if (category.isDefault) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.cannotDeleteDefault)));
    return false;
  }

  final confirmed = await confirmDestructive(
    context,
    title: l10n.deleteCategoryTitle,
    message: l10n.deleteCategoryConfirm(category.label(context)),
  );
  if (!confirmed) return false;

  final repo = getIt<ICategoryRepository>();
  await repo.delete(category.id);
  await SyncQueueHelper.queueDelete(
    collection: AppConstants.categoriesCollection,
    documentId: category.id,
  );

  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.categoryDeleted),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => saveCategory(category, isNew: false),
        ),
      ),
    );
  return true;
}

/// Stores a category locally and queues it for the cloud.
Future<void> saveCategory(CategoryModel category, {required bool isNew}) async {
  final repo = getIt<ICategoryRepository>();
  final saved = isNew
      ? await repo.create(category)
      : await repo.update(category);
  await SyncQueueHelper.queue(
    operation: isNew ? SyncOperation.create : SyncOperation.update,
    collection: AppConstants.categoriesCollection,
    documentId: saved.id,
    payload: saved.toJson(),
  );
}
