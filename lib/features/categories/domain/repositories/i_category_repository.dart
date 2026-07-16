import '../../data/models/category_model.dart';
import '../../../../core/constants/app_enums.dart';

/// Abstract contract for category persistence.
abstract class ICategoryRepository {
  /// Stream of all non-deleted categories for a given [kind], sorted by [sortOrder].
  Stream<List<CategoryModel>> watchByKind(CategoryKind kind);

  /// One-shot fetch of all non-deleted categories.
  Future<List<CategoryModel>> getAll();

  /// Returns a single category by [id], or null.
  Future<CategoryModel?> getById(String id);

  /// Persists a new category. Returns the saved model.
  Future<CategoryModel> create(CategoryModel category);

  /// Updates an existing category. Returns the updated model.
  Future<CategoryModel> update(CategoryModel category);

  /// Soft-deletes a category. Throws if [isDefault] is true.
  Future<void> delete(String id);

  /// Reorders categories by saving [sortOrder] for each entry in [ordered].
  Future<void> reorder(List<CategoryModel> ordered);

  /// Returns all categories that have not yet been synced.
  Future<List<CategoryModel>> getUnsynced();

  /// Marks a list of categories as synced.
  Future<void> markSynced(List<String> ids);

  /// Returns true if the categories box has been seeded already.
  Future<bool> isSeeded();
}
