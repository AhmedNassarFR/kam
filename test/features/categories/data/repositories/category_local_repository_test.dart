import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:kam/core/constants/app_constants.dart';
import 'package:kam/core/constants/app_enums.dart';
import 'package:kam/features/categories/data/models/category_model.dart';
import 'package:kam/features/categories/data/models/category_hive_adapter.dart';
import 'package:kam/features/categories/data/repositories/category_local_repository.dart';

void main() {
  late Box<CategoryModel> box;
  late CategoryLocalRepository repository;

  setUpAll(() async {
    // Initialize Hive for testing
    final tempDir = Directory.systemTemp.createTempSync();
    Hive.init(tempDir.path);
    try {
      Hive.registerAdapter(CategoryModelAdapter());
    } catch (_) {
      // Adapter might be registered already
    }
  });

  setUp(() async {
    box = await Hive.openBox<CategoryModel>(AppConstants.categoriesBox);
    repository = CategoryLocalRepository();
  });

  tearDown(() async {
    await box.clear();
    await box.close();
  });

  test('Create Category - saves to Hive box', () async {
    final cat = CategoryModel(
      id: 'test_cat_1',
      nameAr: 'طعام',
      name: 'Food',
      icon: 'fastfood',
      colorValue: 0xFF123456,
      kind: CategoryKind.expense,
      sortOrder: 0,
      updatedAt: DateTime.now(),
    );

    final saved = await repository.create(cat);

    expect(saved.id, 'test_cat_1');
    expect(box.get('test_cat_1'), isNotNull);
    expect(box.get('test_cat_1')!.name, 'Food');
  });

  test('GetAll - returns sorted non-deleted categories', () async {
    final cat1 = CategoryModel(
      id: 'cat_1',
      nameAr: 'طعام',
      name: 'Food',
      icon: 'fastfood',
      colorValue: 0xFF123456,
      kind: CategoryKind.expense,
      sortOrder: 2,
      updatedAt: DateTime.now(),
    );
    final cat2 = CategoryModel(
      id: 'cat_2',
      nameAr: 'راتب',
      name: 'Salary',
      icon: 'work',
      colorValue: 0xFF654321,
      kind: CategoryKind.income,
      sortOrder: 1,
      updatedAt: DateTime.now(),
    );
    final catDeleted = CategoryModel(
      id: 'cat_deleted',
      nameAr: 'ملغي',
      name: 'Deleted',
      icon: 'delete',
      colorValue: 0xFF999999,
      kind: CategoryKind.expense,
      sortOrder: 0,
      isDeleted: true,
      updatedAt: DateTime.now(),
    );

    await repository.create(cat1);
    await repository.create(cat2);
    await repository.create(catDeleted);

    final all = await repository.getAll();

    expect(all.length, 2);
    expect(all[0].id, 'cat_2'); // sortOrder 1 comes before 2
    expect(all[1].id, 'cat_1');
  });

  test('Delete Category - fails for default categories, soft-deletes custom categories', () async {
    final defaultCat = CategoryModel(
      id: 'default_cat',
      nameAr: 'عام',
      name: 'General',
      icon: 'category',
      colorValue: 0xFF111111,
      kind: CategoryKind.expense,
      isDefault: true,
      sortOrder: 0,
      updatedAt: DateTime.now(),
    );
    final customCat = CategoryModel(
      id: 'custom_cat',
      nameAr: 'تخصيص',
      name: 'Custom',
      icon: 'edit',
      colorValue: 0xFF222222,
      kind: CategoryKind.expense,
      isDefault: false,
      sortOrder: 1,
      updatedAt: DateTime.now(),
    );

    await repository.create(defaultCat);
    await repository.create(customCat);

    // Default category deletion should fail
    expect(() => repository.delete('default_cat'), throwsStateError);

    // Custom category deletion should soft-delete
    await repository.delete('custom_cat');
    final fetched = await repository.getById('custom_cat');
    expect(fetched!.isDeleted, isTrue);
  });
}
