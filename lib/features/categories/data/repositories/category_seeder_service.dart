import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_enums.dart';
import '../../data/models/category_model.dart';
import '../../domain/repositories/i_category_repository.dart';

/// Seeds the default expense and income categories on first launch.
/// Safe to call multiple times — checks [ICategoryRepository.isSeeded()] first.
class CategorySeederService {
  const CategorySeederService(this._repository);

  final ICategoryRepository _repository;
  static const _uuid = Uuid();

  /// Seeds defaults if not already done. Returns the count of created categories.
  Future<int> seedIfNeeded() async {
    if (!await _repository.isSeeded()) {
      final categories = [..._expenseCategories(), ..._incomeCategories()];
      for (final cat in categories) {
        await _repository.create(cat);
      }
      return categories.length;
    }
    // For existing installations, ensure the 3 default SMS/InstaPay categories exist
    return await ensureSmsDefaultCategoriesExist();
  }

  /// Ensures that the 3 default SMS categories exist even if the database was seeded earlier.
  Future<int> ensureSmsDefaultCategoriesExist() async {
    final existing = await _repository.getAll();
    final now = DateTime.now();
    var added = 0;

    final hasInstaPayReceived = existing.any((c) =>
        c.kind == CategoryKind.income &&
        (c.name == 'InstaPay Received' || c.nameAr == 'استلام إنستاباي'));
    if (!hasInstaPayReceived) {
      await _repository.create(CategoryModel(
        id: _uuid.v4(),
        name: 'InstaPay Received',
        nameAr: 'استلام إنستاباي',
        colorValue: 0xFF00C896,
        icon: Icons.call_received.codePoint.toString(),
        kind: CategoryKind.income,
        isDefault: true,
        sortOrder: existing.where((c) => c.kind == CategoryKind.income).length,
        updatedAt: now,
      ));
      added++;
    }

    final hasInstaPaySent = existing.any((c) =>
        c.kind == CategoryKind.expense &&
        (c.name == 'InstaPay Sent' || c.nameAr == 'إرسال إنستاباي'));
    if (!hasInstaPaySent) {
      await _repository.create(CategoryModel(
        id: _uuid.v4(),
        name: 'InstaPay Sent',
        nameAr: 'إرسال إنستاباي',
        colorValue: 0xFF9B5DE5,
        icon: Icons.call_made.codePoint.toString(),
        kind: CategoryKind.expense,
        isDefault: true,
        sortOrder: existing.where((c) => c.kind == CategoryKind.expense).length,
        updatedAt: now,
      ));
      added++;
    }

    final hasPurchased = existing.any((c) =>
        c.kind == CategoryKind.expense &&
        (c.name == 'Purchased' ||
            c.name == 'InstaPay Purchase' ||
            c.nameAr == 'مشتريات إنستاباي'));
    if (!hasPurchased) {
      await _repository.create(CategoryModel(
        id: _uuid.v4(),
        name: 'Purchased',
        nameAr: 'مشتريات إنستاباي',
        colorValue: 0xFFFF5F7E,
        icon: Icons.shopping_cart.codePoint.toString(),
        kind: CategoryKind.expense,
        isDefault: true,
        sortOrder:
            existing.where((c) => c.kind == CategoryKind.expense).length + 1,
        updatedAt: now,
      ));
      added++;
    }

    return added;
  }

  // ── Default Expense Categories (38) ───────────────────────────────────────
  List<CategoryModel> _expenseCategories() {
    final now = DateTime.now();
    final defs = [
      ('Electricity', 'كهرباء', Icons.electrical_services, 0xFFFFB443),
      ('Water', 'مياه', Icons.water_drop, 0xFF4DA6FF),
      ('Gas', 'غاز', Icons.local_fire_department, 0xFFFF6B6B),
      ('Internet', 'إنترنت', Icons.wifi, 0xFF6C63FF),
      ('Mobile', 'موبايل', Icons.phone_android, 0xFF9B5DE5),
      ('Rent', 'إيجار', Icons.home, 0xFF00D4AA),
      ('Mortgage', 'رهن عقاري', Icons.account_balance, 0xFF48CAE4),
      ('Groceries', 'بقالة', Icons.shopping_cart, 0xFF00C896),
      ('Restaurants', 'مطاعم', Icons.restaurant, 0xFFFF5F7E),
      ('Coffee', 'قهوة', Icons.coffee, 0xFFA0522D),
      ('Transportation', 'مواصلات', Icons.directions_bus, 0xFF6C63FF),
      ('Fuel', 'وقود', Icons.local_gas_station, 0xFFFF6B6B),
      ('Car Maintenance', 'صيانة سيارة', Icons.car_repair, 0xFF8A94A6),
      ('Healthcare', 'رعاية صحية', Icons.health_and_safety, 0xFF00C896),
      ('Pharmacy', 'صيدلية', Icons.medication, 0xFFFF5F7E),
      ('Doctor', 'طبيب', Icons.medical_services, 0xFF4DA6FF),
      ('Education', 'تعليم', Icons.school, 0xFF6C63FF),
      ('Clothing', 'ملابس', Icons.checkroom, 0xFFF15BB5),
      ('Shopping', 'تسوق', Icons.shopping_bag, 0xFF9B5DE5),
      ('Entertainment', 'ترفيه', Icons.movie, 0xFFFFB443),
      ('Travel', 'سفر', Icons.flight, 0xFF00BBF9),
      ('Subscriptions', 'اشتراكات', Icons.subscriptions, 0xFF6C63FF),
      ('Insurance', 'تأمين', Icons.security, 0xFF48CAE4),
      ('Savings', 'مدخرات', Icons.savings, 0xFFFFB443),
      ('Charity', 'صدقة', Icons.volunteer_activism, 0xFF00C896),
      ('Family', 'أسرة', Icons.family_restroom, 0xFFF15BB5),
      ('Kids', 'أطفال', Icons.child_care, 0xFF9B5DE5),
      ('Pets', 'حيوانات أليفة', Icons.pets, 0xFFA0522D),
      ('Taxes', 'ضرائب', Icons.account_balance_wallet, 0xFFFF6B6B),
      ('Home Maintenance', 'صيانة منزل', Icons.home_repair_service, 0xFF8A94A6),
      ('Furniture', 'أثاث', Icons.chair, 0xFFA0522D),
      ('Electronics', 'إلكترونيات', Icons.devices, 0xFF4DA6FF),
      ('Personal Care', 'عناية شخصية', Icons.spa, 0xFFF15BB5),
      ('Gym', 'جيم', Icons.fitness_center, 0xFF00C896),
      ('Sports', 'رياضة', Icons.sports_soccer, 0xFF00BBF9),
      ('InstaPay Sent', 'إرسال إنستاباي', Icons.call_made, 0xFF9B5DE5),
      ('Purchased', 'مشتريات إنستاباي', Icons.shopping_cart, 0xFFFF5F7E),
      ('Other', 'أخرى', Icons.more_horiz, 0xFF8A94A6),
    ];

    return defs.asMap().entries.map((e) {
      final idx = e.key;
      final (name, nameAr, icon, color) = e.value;
      return CategoryModel(
        id: _uuid.v4(),
        name: name,
        nameAr: nameAr,
        colorValue: color,
        icon: icon.codePoint.toString(),
        kind: CategoryKind.expense,
        isDefault: true,
        sortOrder: idx,
        updatedAt: now,
      );
    }).toList();
  }

  // ── Default Income Categories (11) ────────────────────────────────────────
  List<CategoryModel> _incomeCategories() {
    final now = DateTime.now();
    final defs = [
      ('Salary', 'راتب', Icons.payments, 0xFF00C896),
      ('Freelance', 'عمل حر', Icons.laptop, 0xFF6C63FF),
      ('Business', 'أعمال', Icons.business, 0xFF00BBF9),
      ('Investment', 'استثمار', Icons.trending_up, 0xFFFFB443),
      ('Gift', 'هدية', Icons.card_giftcard, 0xFFF15BB5),
      ('Bonus', 'مكافأة', Icons.emoji_events, 0xFFFFB443),
      ('Refund', 'استرداد', Icons.undo, 0xFF4DA6FF),
      ('Rental Income', 'دخل إيجار', Icons.home_work, 0xFF48CAE4),
      ('Side Gig', 'عمل جانبي', Icons.work_outline, 0xFF9B5DE5),
      ('InstaPay Received', 'استلام إنستاباي', Icons.call_received, 0xFF00C896),
      ('Other', 'أخرى', Icons.more_horiz, 0xFF8A94A6),
    ];

    return defs.asMap().entries.map((e) {
      final idx = e.key;
      final (name, nameAr, icon, color) = e.value;
      return CategoryModel(
        id: _uuid.v4(),
        name: name,
        nameAr: nameAr,
        colorValue: color,
        icon: icon.codePoint.toString(),
        kind: CategoryKind.income,
        isDefault: true,
        sortOrder: idx,
        updatedAt: now,
      );
    }).toList();
  }
}
