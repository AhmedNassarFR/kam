import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/transaction_model.dart';
import '../../../../core/constants/app_constants.dart';

/// Repository for syncing transactions with Cloud Firestore.
/// Uses user isolation under `/users/{userId}/transactions/{transactionId}`.
class FirestoreTransactionRepository {
  FirestoreTransactionRepository({FirebaseFirestore? firestore})
      : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  bool get _isAvailable => _firestore != null;

  /// Uploads a transaction to Firestore.
  Future<void> uploadTransaction(String userId, TransactionModel transaction) async {
    if (!_isAvailable) return;
    try {
      final docRef = _firestore!
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.transactionsCollection)
          .doc(transaction.id);

      await docRef.set(transaction.toJson());
    } catch (e) {
      debugPrint('FirestoreTransactionRepository.uploadTransaction failed: $e');
      rethrow;
    }
  }

  /// Deletes a transaction from Firestore.
  Future<void> deleteTransaction(String userId, String transactionId) async {
    if (!_isAvailable) return;
    try {
      final docRef = _firestore!
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.transactionsCollection)
          .doc(transactionId);

      await docRef.delete();
    } catch (e) {
      debugPrint('FirestoreTransactionRepository.deleteTransaction failed: $e');
      rethrow;
    }
  }

  /// Fetches all transactions changed since [lastSynced].
  Future<List<TransactionModel>> fetchChangedTransactions(
    String userId,
    DateTime? lastSynced,
  ) async {
    if (!_isAvailable) return [];
    try {
      var query = _firestore!
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.transactionsCollection)
          .where('updatedAt', isGreaterThan: lastSynced?.toIso8601String() ?? '');

      final snapshot = await query.get();
      return snapshot.docs.map((doc) => TransactionModel.fromJson(doc.data())).toList();
    } catch (e) {
      debugPrint('FirestoreTransactionRepository.fetchChangedTransactions failed: $e');
      rethrow;
    }
  }

  /// Batch uploads multiple transactions.
  Future<void> uploadBatch(String userId, List<TransactionModel> transactions) async {
    if (!_isAvailable || transactions.isEmpty) return;
    try {
      final batch = _firestore!.batch();
      for (final tx in transactions) {
        final docRef = _firestore
            .collection(AppConstants.usersCollection)
            .doc(userId)
            .collection(AppConstants.transactionsCollection)
            .doc(tx.id);
        batch.set(docRef, tx.toJson());
      }
      await batch.commit();
    } catch (e) {
      debugPrint('FirestoreTransactionRepository.uploadBatch failed: $e');
      rethrow;
    }
  }
}
