import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/router/app_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/icon_resolver.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../data/models/category_model.dart';
import '../../domain/repositories/i_category_repository.dart';
import '../providers/categories_provider.dart';

/// Bottom sheet picker to select a category with search and management support.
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
  ConsumerState<CategoryPickerSheet> createState() => _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends ConsumerState<CategoryPickerSheet> {
  late final TextEditingController _searchController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final categoriesAsync = widget.kind == CategoryKind.expense
        ? ref.watch(expenseCategoriesProvider)
        : ref.watch(incomeCategoriesProvider);

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: AppRadius.bottomSheet,
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header Bar ───────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
                Text(
                  localizations.selectCategoryTitle,
                  style: AppTextStyles.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    context.push(AppRoutes.categories);
                  },
                  icon: const Icon(Icons.tune_rounded, size: 18),
                  label: Text(
                    localizations.manageCategories,
                    style: AppTextStyles.labelSmall.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            // ── Search Bar ───────────────────────────────────────────────
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value.trim().toLowerCase()),
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: localizations.searchHint,
                hintTextDirection: TextDirection.rtl,
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerLowest,
                border: OutlineInputBorder(
                  borderRadius: AppRadius.card,
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppRadius.card,
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Scrollable Categories Grid ───────────────────────────────
            Expanded(
              child: categoriesAsync.when(
                data: (categories) {
                  final filtered = categories.where((cat) {
                    if (_searchQuery.isEmpty) return true;
                    return cat.nameAr.toLowerCase().contains(_searchQuery) ||
                        cat.name.toLowerCase().contains(_searchQuery);
                  }).toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.category_outlined,
                            size: 48,
                            color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            localizations.noMatchingTransactions,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: AppSpacing.sm,
                      mainAxisSpacing: AppSpacing.sm,
                      childAspectRatio: 0.82,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final cat = filtered[index];
                      final isSelected = cat.id == widget.selectedCategoryId;
                      final catColor = Color(cat.colorValue);
                      final iconData = IconResolver.fromCodePointString(cat.icon);

                      return InkWell(
                        onTap: () {
                          widget.onSelected(cat);
                          Navigator.pop(context);
                        },
                        borderRadius: AppRadius.card,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? catColor.withValues(alpha: 0.15)
                                : Theme.of(context).colorScheme.surfaceContainerLow.withValues(alpha: 0.4),
                            borderRadius: AppRadius.card,
                            border: Border.all(
                              color: isSelected ? catColor : Colors.transparent,
                              width: isSelected ? 2.0 : 1.0,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: catColor.withValues(alpha: 0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      iconData,
                                      color: catColor,
                                      size: 22,
                                    ),
                                  ),
                                  if (isSelected)
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: BoxDecoration(
                                          color: catColor,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.check,
                                          size: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 2),
                                child: Text(
                                  cat.nameAr,
                                  style: AppTextStyles.labelSmall.copyWith(
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isSelected
                                        ? catColor
                                        : Theme.of(context).colorScheme.onSurface,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
                error: (err, _) => Center(
                  child: Text(localizations.errorLoadingCategories(err)),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // ── Action Buttons ───────────────────────────────────────────
            AppButton(
              label: localizations.addNewCategory,
              variant: AppButtonVariant.secondary,
              icon: Icons.add,
              onPressed: () {
                Navigator.pop(context);
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => CategoryEditorSheet(kind: widget.kind),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Sheet to create/edit a category.
class CategoryEditorSheet extends StatefulWidget {
  const CategoryEditorSheet({
    super.key,
    required this.kind,
    this.category,
  });

  final CategoryKind kind;
  final CategoryModel? category;

  @override
  State<CategoryEditorSheet> createState() => _CategoryEditorSheetState();
}

class _CategoryEditorSheetState extends State<CategoryEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _nameEnController;

  final List<int> _colors = [
    0xFF00C896,
    0xFFFF5F7E,
    0xFFFFB443,
    0xFF6C63FF,
    0xFF00D4AA,
    0xFF4DA6FF,
    0xFF9B5DE5,
    0xFFF15BB5,
    0xFFA0522D,
    0xFF8A94A6,
  ];

  late int _selectedColor;
  late IconData _selectedIcon;

  final List<IconData> _icons = [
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
  ];

  @override
  void initState() {
    super.initState();
    final cat = widget.category;
    _nameController = TextEditingController(text: cat?.nameAr ?? '');
    _nameEnController = TextEditingController(text: cat?.name ?? '');

    _selectedColor = cat?.colorValue ?? _colors.first;

    if (cat != null) {
      _selectedIcon = IconResolver.fromCodePointString(cat.icon);
    } else {
      _selectedIcon = _icons.first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameEnController.dispose();
    super.dispose();
  }

  Future<void> _saveCategory() async {
    if (!_formKey.currentState!.validate()) return;

    final repository = getIt<ICategoryRepository>();
    final allCats = await repository.getAll();

    final catId = widget.category?.id ?? const Uuid().v4();
    final newCat = CategoryModel(
      id: catId,
      name: _nameEnController.text.trim(),
      nameAr: _nameController.text.trim(),
      colorValue: _selectedColor,
      icon: _selectedIcon.codePoint.toString(),
      kind: widget.kind,
      isDefault: false,
      sortOrder: widget.category?.sortOrder ?? allCats.length,
      updatedAt: DateTime.now(),
    );

    if (widget.category != null) {
      await repository.update(newCat);
    } else {
      await repository.create(newCat);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: AppRadius.bottomSheet,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      widget.category != null ? localizations.editCategory : localizations.newCategory,
                      style: AppTextStyles.headlineSmall.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                AppTextField(
                  controller: _nameController,
                  label: localizations.categoryNameAr,
                  hint: 'مثال: مشتريات البقالة',
                  textInputAction: TextInputAction.next,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return localizations.enterAmount;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),

                AppTextField(
                  controller: _nameEnController,
                  label: localizations.categoryNameEn,
                  hint: 'Example: Groceries',
                  textInputAction: TextInputAction.done,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return localizations.enterAmount;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.xl),

                Text(
                  localizations.selectColor,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _colors.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final colorVal = _colors[index];
                      final isSelected = _selectedColor == colorVal;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedColor = colorVal),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Color(colorVal),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(context).colorScheme.onSurface
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                Text(
                  localizations.selectIcon,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 120,
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 6,
                      crossAxisSpacing: AppSpacing.sm,
                      mainAxisSpacing: AppSpacing.sm,
                    ),
                    itemCount: _icons.length,
                    itemBuilder: (context, index) {
                      final icon = _icons[index];
                      final isSelected = _selectedIcon == icon;
                      final selectedCol = Color(_selectedColor);

                      return GestureDetector(
                        onTap: () => setState(() => _selectedIcon = icon),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? selectedCol.withValues(alpha: 0.15)
                                : Colors.transparent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? selectedCol : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            icon,
                            color: isSelected
                                ? selectedCol
                                : Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                            size: 24,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.xl2),

                AppButton(
                  label: localizations.saveCategory,
                  onPressed: _saveCategory,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
