import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../data/models/category_model.dart';
import '../../domain/repositories/i_category_repository.dart';
import '../providers/categories_provider.dart';

/// Bottom sheet picker to select a category.
/// Contains a grid list of existing categories and a button to create a new one.
class CategoryPickerSheet extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = kind == CategoryKind.expense
        ? ref.watch(expenseCategoriesProvider)
        : ref.watch(incomeCategoriesProvider);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: AppRadius.bottomSheet,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // ── Header (RTL) ────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
                Text(
                  'اختر التصنيف',
                  style: AppTextStyles.headlineSmall.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Categories Grid ──────────────────────────────────────────────
            Flexible(
              child: categoriesAsync.when(
                data: (categories) {
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: AppSpacing.md,
                      mainAxisSpacing: AppSpacing.md,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final isSelected = cat.id == selectedCategoryId;
                      final catColor = Color(cat.colorValue);

                      // Decode Icon
                      final iconCodePoint = int.tryParse(cat.icon);
                      final iconData = iconCodePoint != null
                          ? IconData(iconCodePoint, fontFamily: 'MaterialIcons')
                          : Icons.category_rounded;

                      return InkWell(
                        onTap: () {
                          onSelected(cat);
                          Navigator.pop(context);
                        },
                        borderRadius: AppRadius.card,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? catColor.withValues(alpha: 0.15)
                                : Colors.transparent,
                            borderRadius: AppRadius.card,
                            border: Border.all(
                              color: isSelected ? catColor : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: catColor.withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  iconData,
                                  color: catColor,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                cat.nameAr,
                                style: AppTextStyles.labelSmall.copyWith(
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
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
                  child: Text('خطأ في تحميل التصنيفات: $err'),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // ── Add New Category Button ──────────────────────────────────────
            AppButton(
              label: 'إضافة تصنيف جديد',
              variant: AppButtonVariant.secondary,
              icon: Icons.add,
              onPressed: () {
                Navigator.pop(context);
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => CategoryEditorSheet(kind: kind),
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

  // Curated color options
  final List<int> _colors = [
    0xFF00C896, // Green
    0xFFFF5F7E, // Coral Red
    0xFFFFB443, // Amber
    0xFF6C63FF, // Violet
    0xFF00D4AA, // Teal
    0xFF4DA6FF, // Blue
    0xFF9B5DE5, // Purple
    0xFFF15BB5, // Pink
    0xFFA0522D, // Brown
    0xFF8A94A6, // Gray
  ];

  // Selected values
  late int _selectedColor;
  late IconData _selectedIcon;

  // Popular icons to choose from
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
      final codePoint = int.tryParse(cat.icon);
      _selectedIcon = codePoint != null
          ? IconData(codePoint, fontFamily: 'MaterialIcons')
          : _icons.first;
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
                // ── Header (RTL) ────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      widget.category != null ? 'تعديل التصنيف' : 'تصنيف جديد',
                      style: AppTextStyles.headlineSmall.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // ── Name input (Arabic) ─────────────────────────────────────
                AppTextField(
                  controller: _nameController,
                  label: 'اسم التصنيف (بالعربية)',
                  hint: 'مثال: مشتريات البقالة',
                  textInputAction: TextInputAction.next,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'الرجاء إدخال اسم التصنيف';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),

                // ── Name input (English) ────────────────────────────────────
                AppTextField(
                  controller: _nameEnController,
                  label: 'اسم التصنيف (بالإنجليزية)',
                  hint: 'Example: Groceries',
                  textInputAction: TextInputAction.done,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'الرجاء إدخال اسم التصنيف بالإنجليزية';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.xl),

                // ── Color Picker Grid ────────────────────────────────────────
                Text(
                  'اختر اللون',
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

                // ── Icon Picker Grid ─────────────────────────────────────────
                Text(
                  'اختر الأيقونة',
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

                // ── Action CTA ──────────────────────────────────────────────
                AppButton(
                  label: 'حفظ التصنيف',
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
