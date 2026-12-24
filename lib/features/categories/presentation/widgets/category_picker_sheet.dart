import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/icon_resolver.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/models/category_model.dart';
import '../../domain/repositories/i_category_repository.dart';
import '../category_actions.dart';
import '../providers/categories_provider.dart';
import 'category_display.dart';

/// Pick a category from a searchable grid. Tapping one selects it and closes.
class CategoryPickerSheet extends ConsumerStatefulWidget {
  const CategoryPickerSheet({
    super.key,
    required this.kind,
    required this.selectedCategoryId,
    required this.onSelected,
  });

  final CategoryKind kind;
  final String? selectedCategoryId;
  final ValueChanged<CategoryModel> onSelected;

  @override
  ConsumerState<CategoryPickerSheet> createState() =>
      _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends ConsumerState<CategoryPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.kam;
    final categoriesAsync = ref.watch(
      widget.kind.isExpense
          ? expenseCategoriesProvider
          : incomeCategoriesProvider,
    );

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: AppSheet(
        title: l10n.selectCategoryTitle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.md,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: categoriesAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) =>
                      Center(child: Text(l10n.errorLoadingCategories(err))),
                  data: (categories) {
                    final matches = _query.isEmpty
                        ? categories
                        : categories
                              .where(
                                (c) =>
                                    c.nameAr.toLowerCase().contains(_query) ||
                                    c.name.toLowerCase().contains(_query),
                              )
                              .toList();

                    if (matches.isEmpty) {
                      return AppEmptyState(
                        icon: Icons.category_outlined,
                        title: l10n.noCategoriesYet,
                      );
                    }

                    return GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            crossAxisSpacing: AppSpacing.sm,
                            mainAxisSpacing: AppSpacing.sm,
                            childAspectRatio: 0.82,
                          ),
                      itemCount: matches.length,
                      itemBuilder: (context, index) {
                        final category = matches[index];
                        final selected =
                            category.id == widget.selectedCategoryId;
                        return InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            widget.onSelected(category);
                            Navigator.pop(context);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: selected ? p.surface2 : Colors.transparent,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: selected
                                    ? p.textPrimary
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CategoryAvatar(
                                  icon: category.icon,
                                  colorValue: category.colorValue,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  category.label(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: p.textPrimary,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: l10n.addNewCategory,
                      icon: Icons.add_rounded,
                      variant: AppButtonVariant.secondary,
                      onPressed: () {
                        // The sheet's own context dies with the pop.
                        final navigator = Navigator.of(context);
                        navigator.pop();
                        showAppSheet<void>(
                          navigator.context,
                          builder: (_) =>
                              CategoryEditorSheet(kind: widget.kind),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppIconButton(
                    icon: Icons.tune_rounded,
                    tooltip: l10n.manageCategories,
                    size: 52,
                    onPressed: () {
                      final router = GoRouter.of(context);
                      Navigator.pop(context);
                      router.push(AppRoutes.categories);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Create or edit a category. The check in the header and the button at the
/// bottom both save; they unlock once the category has a name.
class CategoryEditorSheet extends StatefulWidget {
  const CategoryEditorSheet({super.key, required this.kind, this.category});

  final CategoryKind kind;
  final CategoryModel? category;

  @override
  State<CategoryEditorSheet> createState() => _CategoryEditorSheetState();
}

class _CategoryEditorSheetState extends State<CategoryEditorSheet> {
  // Every icon here has an entry in IconResolver, which release builds need.
  static const _icons = [
    Icons.shopping_cart,
    Icons.restaurant,
    Icons.coffee,
    Icons.electrical_services,
    Icons.water_drop,
    Icons.local_fire_department,
    Icons.wifi,
    Icons.phone_android,
    Icons.home,
    Icons.directions_bus,
    Icons.local_gas_station,
    Icons.car_repair,
    Icons.health_and_safety,
    Icons.medication,
    Icons.school,
    Icons.checkroom,
    Icons.shopping_bag,
    Icons.movie,
    Icons.flight,
    Icons.payments,
    Icons.laptop,
    Icons.business,
    Icons.trending_up,
    Icons.card_giftcard,
    Icons.savings,
    Icons.pets,
    Icons.fitness_center,
    Icons.sports_soccer,
    Icons.family_restroom,
    Icons.more_horiz,
  ];

  late final _nameArController = TextEditingController(
    text: widget.category?.nameAr ?? '',
  );
  late final _nameEnController = TextEditingController(
    text: widget.category?.name ?? '',
  );
  late int _color =
      widget.category?.colorValue ?? AppColors.categoryPalette.first.toARGB32();
  late IconData _icon = widget.category == null
      ? _icons.first
      : IconResolver.fromCodePointString(widget.category!.icon);
  bool _saving = false;

  bool get _hasName =>
      _nameArController.text.trim().isNotEmpty ||
      _nameEnController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_hasName) return;
    setState(() => _saving = true);

    // One name is enough; the other language shows the same text.
    final nameAr = _nameArController.text.trim();
    final nameEn = _nameEnController.text.trim();
    final existing = widget.category;

    final category = CategoryModel(
      id: existing?.id ?? const Uuid().v4(),
      name: nameEn.isEmpty ? nameAr : nameEn,
      nameAr: nameAr.isEmpty ? nameEn : nameAr,
      colorValue: _color,
      icon: _icon.codePoint.toString(),
      kind: widget.kind,
      isDefault: existing?.isDefault ?? false,
      sortOrder:
          existing?.sortOrder ??
          (await getIt<ICategoryRepository>().getAll()).length,
      updatedAt: DateTime.now(),
    );
    await saveCategory(category, isNew: existing == null);

    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final navigator = Navigator.of(context);
    final deleted = await deleteCategoryWithUndo(context, widget.category!);
    if (deleted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.kam;
    final existing = widget.category;
    final selectedColor = Color(_color);
    final onSave = _hasName && !_saving ? _save : null;

    return AppSheet(
      title: existing == null ? l10n.newCategory : l10n.editCategory,
      hasConfirm: true,
      onConfirm: onSave,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              controller: _nameArController,
              label: l10n.categoryNameAr,
              textDirection: TextDirection.rtl,
              textInputAction: TextInputAction.next,
              autofocus: existing == null,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _nameEnController,
              label: l10n.categoryNameEn,
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
            ),
            SectionLabel(l10n.selectColor),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: AppColors.categoryPalette.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.md),
                itemBuilder: (context, index) {
                  final color = AppColors.categoryPalette[index];
                  final selected = color.toARGB32() == _color;
                  return GestureDetector(
                    onTap: () => setState(() => _color = color.toARGB32()),
                    child: Container(
                      width: 44,
                      height: 44,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected ? p.textPrimary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SectionLabel(l10n.selectIcon),
            GridView.count(
              crossAxisCount: 6,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              children: [
                for (final icon in _icons)
                  GestureDetector(
                    onTap: () => setState(() => _icon = icon),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: icon == _icon
                            ? selectedColor.withValues(alpha: 0.16)
                            : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 22,
                        color: icon == _icon ? selectedColor : p.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl2),
            AppButton(
              label: l10n.saveCategory,
              isLoading: _saving,
              onPressed: _hasName ? _save : null,
            ),
            if (existing != null && !existing.isDefault) ...[
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: l10n.delete,
                icon: Icons.delete_outline_rounded,
                variant: AppButtonVariant.danger,
                onPressed: _delete,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
