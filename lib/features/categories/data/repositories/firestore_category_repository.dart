import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/category_model.dart';
import '../../../../core/constants/app_constants.dart';

/// Repository for syncing categories with Cloud Firestore.
/// Uses user isolation under `/users/{userId}/categories/{categoryId}`.
class FirestoreCategoryRepository {
  FirestoreCategoryRepository({FirebaseFirestore? firestore})
      : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  bool get _isAvailable => _firestore != null;

  /// Uploads a category to Firestore.
  Future<void> uploadCategory(String userId, CategoryModel category) async {
    if (!_isAvailable) return;
    try {
      final docRef = _firestore!
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.categoriesCollection)
          .doc(category.id);

      await docRef.set(category.toJson());
    } catch (e) {
      debugPrint('FirestoreCategoryRepository.uploadCategory failed: $e');
      rethrow;
    }
  }

  /// Deletes a category from Firestore.
  Future<void> deleteCategory(String userId, String categoryId) async {
    if (!_isAvailable) return;
    try {
      final docRef = _firestore!
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.categoriesCollection)
          .doc(categoryId);

      await docRef.delete();
    } catch (e) {
      debugPrint('FirestoreCategoryRepository.deleteCategory failed: $e');
      rethrow;
    }
  }

  /// Fetches all categories changed since [lastSynced].
  Future<List<CategoryModel>> fetchChangedCategories(
    String userId,
    DateTime? lastSynced,
  ) async {
    if (!_isAvailable) return [];
    try {
      var query = _firestore!
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.categoriesCollection)
          .where('updatedAt', isGreaterThan: lastSynced?.toIso8601String() ?? '');

      final snapshot = await query.get();
      return snapshot.docs.map((doc) => CategoryModel.fromJson(doc.data())).toList();
    } catch (e) {
      debugPrint('FirestoreCategoryRepository.fetchChangedCategories failed: $e');
      rethrow;
    }
  }

  /// Batch uploads multiple categories.
  Future<void> uploadBatch(String userId, List<CategoryModel> categories) async {
    if (!_isAvailable || categories.isEmpty) return;
    try {
      final batch = _firestore!.batch();
      for (final cat in categories) {
        final docRef = _firestore
            .collection(AppConstants.usersCollection)
            .doc(userId)
            .collection(AppConstants.categoriesCollection)
            .doc(cat.id);
        batch.set(docRef, cat.toJson());
      }
      await batch.commit();
    } catch (e) {
      debugPrint('FirestoreCategoryRepository.uploadBatch failed: $e');
      rethrow;
    }
  }
}
