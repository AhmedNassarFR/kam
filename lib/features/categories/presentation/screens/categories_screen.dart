import 'package:flutter/material.dart';
import '../../../../core/utils/icon_resolver.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/sync/sync_queue_helper.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/models/category_model.dart';
import '../../domain/repositories/i_category_repository.dart';
import '../providers/categories_provider.dart';
import '../widgets/category_picker_sheet.dart';

/// Screen managing Categories list with drag-to-reorder, edit, and delete support.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openCategoryEditor([CategoryModel? cat, CategoryKind kind = CategoryKind.expense]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CategoryEditorSheet(
        kind: kind,
        category: cat,
      ),
    );
  }

  Future<void> _deleteCategory(CategoryModel cat) async {
    final localizations = AppLocalizations.of(context)!;
    if (cat.isDefault) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.cannotDeleteDefault),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.deleteCategoryTitle, textAlign: TextAlign.right),
        content: Text(
          localizations.deleteCategoryConfirm(cat.nameAr),
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(localizations.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(localizations.delete, style: const TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final repository = getIt<ICategoryRepository>();
      await repository.delete(cat.id);
      await SyncQueueHelper.queueDelete(
        collection: AppConstants.categoriesCollection,
        documentId: cat.id,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizations.categoryDeleted),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  Future<void> _handleReorder(
    int oldIndex,
    int newIndex,
    List<CategoryModel> categories,
  ) async {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final list = List<CategoryModel>.from(categories);
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);

    final repository = getIt<ICategoryRepository>();
    await repository.reorder(list);

    for (int i = 0; i < list.length; i++) {
      final cat = list[i].copyWith(sortOrder: i, updatedAt: DateTime.now());
      await SyncQueueHelper.queue(
        operation: SyncOperation.update,
        collection: AppConstants.categoriesCollection,
        documentId: cat.id,
        payload: cat.toJson(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final expenseAsync = ref.watch(expenseCategoriesProvider);
    final incomeAsync = ref.watch(incomeCategoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.manageCategories),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: Theme.of(context).colorScheme.onSurface,
          unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
          tabs: [
            Tab(text: localizations.categoriesExpense),
            Tab(text: localizations.categoriesIncome),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCategoryList(
            asyncValue: expenseAsync,
            kind: CategoryKind.expense,
          ),
          _buildCategoryList(
            asyncValue: incomeAsync,
            kind: CategoryKind.income,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final kind =
              _tabController.index == 0 ? CategoryKind.expense : CategoryKind.income;
          _openCategoryEditor(null, kind);
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildCategoryList({
    required AsyncValue<List<CategoryModel>> asyncValue,
    required CategoryKind kind,
  }) {
    final localizations = AppLocalizations.of(context)!;
    return asyncValue.when(
      data: (categories) {
        if (categories.isEmpty) {
          return Center(
            child: Text(
              localizations.noCategoriesYet,
              style: AppTextStyles.bodyMedium,
            ),
          );
        }

        return ReorderableListView.builder(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          itemCount: categories.length,
          onReorder: (oldIdx, newIdx) =>
              _handleReorder(oldIdx, newIdx, categories),
          itemBuilder: (context, index) {
            final cat = categories[index];
            final color = Color(cat.colorValue);

            final iconData = IconResolver.fromCodePointString(cat.icon);

            return Padding(
              key: ValueKey(cat.id),
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.drag_handle_rounded,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.sm),

                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      onPressed: () => _openCategoryEditor(cat, kind),
                    ),
                    if (!cat.isDefault)
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.error,
                          size: 20,
                        ),
                        onPressed: () => _deleteCategory(cat),
                      ),

                    const Spacer(),

                    Text(
                      cat.nameAr,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.end,
                    ),
                    const SizedBox(width: AppSpacing.md),

                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          iconData,
                          color: color,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Text(localizations.errorLoadingCategories(err)),
      ),
    );
  }
}
