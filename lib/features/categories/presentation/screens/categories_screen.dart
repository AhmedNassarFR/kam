import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/sync/sync_queue_helper.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/models/category_model.dart';
import '../../domain/repositories/i_category_repository.dart';
import '../category_actions.dart';
import '../providers/categories_provider.dart';
import '../widgets/category_display.dart';
import '../widgets/category_picker_sheet.dart';

/// Add, edit, reorder and delete categories.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  CategoryKind _kind = CategoryKind.expense;

  void _openEditor([CategoryModel? category]) {
    showAppSheet<void>(
      context,
      builder: (_) => CategoryEditorSheet(kind: _kind, category: category),
    );
  }

  Future<void> _reorder(
    int oldIndex,
    int newIndex,
    List<CategoryModel> categories,
  ) async {
    if (newIndex > oldIndex) newIndex -= 1;
    if (newIndex == oldIndex) return;

    final ordered = List<CategoryModel>.of(categories);
    ordered.insert(newIndex, ordered.removeAt(oldIndex));
    await getIt<ICategoryRepository>().reorder(ordered);

    final now = DateTime.now();
    for (var i = 0; i < ordered.length; i++) {
      // Only the rows whose position changed need to go to the cloud.
      if (ordered[i].id == categories[i].id) continue;
      final moved = ordered[i].copyWith(sortOrder: i, updatedAt: now);
      await SyncQueueHelper.queue(
        operation: SyncOperation.update,
        collection: AppConstants.categoriesCollection,
        documentId: moved.id,
        payload: moved.toJson(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final categoriesAsync = ref.watch(
      _kind.isExpense ? expenseCategoriesProvider : incomeCategoriesProvider,
    );

    return AppScaffold(
      appBar: ScreenHeader(
        title: l10n.manageCategories,
        actions: [
          AppIconButton(
            icon: Icons.add_rounded,
            tooltip: l10n.addNewCategory,
            filled: true,
            onPressed: _openEditor,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenPadding,
              AppSpacing.sm,
              AppSpacing.screenPadding,
              AppSpacing.md,
            ),
            child: AppSegmented<CategoryKind>(
              segments: {
                CategoryKind.expense: l10n.categoriesExpense,
                CategoryKind.income: l10n.categoriesIncome,
              },
              selected: _kind,
              onChanged: (kind) => setState(() => _kind = kind),
            ),
          ),
          Expanded(
            child: categoriesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text(l10n.errorLoadingCategories(err))),
              data: (categories) {
                if (categories.isEmpty) {
                  return AppEmptyState(
                    icon: Icons.category_outlined,
                    title: l10n.noCategoriesYet,
                  );
                }
                return ReorderableListView.builder(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    0,
                    AppSpacing.screenPadding,
                    AppSpacing.xl2 + MediaQuery.paddingOf(context).bottom,
                  ),
                  buildDefaultDragHandles: false,
                  proxyDecorator: (child, _, _) =>
                      Material(color: Colors.transparent, child: child),
                  itemCount: categories.length,
                  onReorder: (from, to) => _reorder(from, to, categories),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return Padding(
                      key: ValueKey(category.id),
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _CategoryRow(
                        index: index,
                        category: category,
                        onEdit: () => _openEditor(category),
                        onDelete: () =>
                            deleteCategoryWithUndo(context, category),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.index,
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  final int index;
  final CategoryModel category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    final l10n = AppLocalizations.of(context)!;

    return AppCard(
      strong: true,
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.md,
        top: AppSpacing.sm,
        bottom: AppSpacing.sm,
      ),
      onTap: onEdit,
      child: Row(
        children: [
          CategoryAvatar(icon: category.icon, colorValue: category.colorValue),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              category.label(context),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
            ),
          ),
          if (!category.isDefault)
            IconButton(
              tooltip: l10n.delete,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: p.expense,
                size: 20,
              ),
              onPressed: onDelete,
            ),
          ReorderableDragStartListener(
            index: index,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              child: Icon(Icons.drag_indicator_rounded, color: p.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
