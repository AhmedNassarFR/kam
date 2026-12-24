import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/constants/app_enums.dart';
import '../../data/models/category_model.dart';
import '../../domain/repositories/i_category_repository.dart';

/// Stream provider for expense categories, sorted by sortOrder.
final expenseCategoriesProvider =
    StreamProvider.autoDispose<List<CategoryModel>>((ref) {
      final repository = getIt<ICategoryRepository>();
      return repository.watchByKind(CategoryKind.expense);
    });

/// Stream provider for income categories, sorted by sortOrder.
final incomeCategoriesProvider =
    StreamProvider.autoDispose<List<CategoryModel>>((ref) {
      final repository = getIt<ICategoryRepository>();
      return repository.watchByKind(CategoryKind.income);
    });
