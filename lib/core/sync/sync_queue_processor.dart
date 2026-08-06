import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../di/injection.dart';
import '../constants/app_constants.dart';
import '../constants/app_enums.dart';
import '../../features/transactions/data/models/transaction_model.dart';
import '../../features/transactions/domain/repositories/i_transaction_repository.dart';
import '../../features/categories/data/models/category_model.dart';
import '../../features/categories/domain/repositories/i_category_repository.dart';
import 'sync_queue_entry.dart';

enum SyncStatus { idle, syncing, error, success }

class SyncQueueProcessor extends ChangeNotifier {
  SyncQueueProcessor() {
    if (Platform.environment.containsKey('FLUTTER_TEST')) {
      return;
    }
    _init();
  }

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  // Lazy getter — defers box access until after Hive boxes are guaranteed open.
  Box<SyncQueueEntry> get _queueBox => Hive.box<SyncQueueEntry>(AppConstants.syncQueueBox);
  final _connectivity = Connectivity();

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _isProcessing = false;
  SyncStatus _status = SyncStatus.idle;

  SyncStatus get status => _status;
  bool get isProcessing => _isProcessing;

  void _init() {
    // Listen to connectivity changes
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((results) {
      final hasConnection = results.any((r) => r != ConnectivityResult.none);
      if (hasConnection) {
        processQueue();
      }
    });

    // Run first processing attempt
    processQueue();
  }

  void _setStatus(SyncStatus newStatus) {
    _status = newStatus;
    notifyListeners();
  }

  /// Manually trigger a full two-way sync: upload local queue, then pull remote updates.
  Future<void> syncNow() async {
    if (_isProcessing) return;
    _setStatus(SyncStatus.syncing);
    try {
      await processQueue();
      await downloadUpdates();
      _setStatus(SyncStatus.success);
    } catch (e) {
      debugPrint('Sync now failed: $e');
      _setStatus(SyncStatus.error);
      rethrow;
    }
  }

  /// Process queued local mutations and upload them to Firestore.
  Future<void> processQueue() async {
    if (_isProcessing) return;
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    final results = await _connectivity.checkConnectivity();
    final hasConnection = results.any((r) => r != ConnectivityResult.none);
    if (!hasConnection) return;

    _isProcessing = true;
    _setStatus(SyncStatus.syncing);

    final entries = _queueBox.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    for (final entry in entries) {
      try {
        await _processEntry(currentUser.uid, entry);
        await _queueBox.delete(entry.id);
      } catch (e) {
        debugPrint('Failed to process sync entry ${entry.id}: $e');
        // Exponential backoff logic: update retry count
        final updatedEntry = entry.copyWith(retries: entry.retries + 1);
        await _queueBox.put(entry.id, updatedEntry);

        // Stop processing rest of queue if it's a connection / Firestore issue
        break;
      }
    }

    _isProcessing = false;
    _setStatus(SyncStatus.idle);
  }

  Future<void> _processEntry(String userId, SyncQueueEntry entry) async {
    final docRef = _firestore
        .collection('users')
        .doc(userId)
        .collection(entry.collection)
        .doc(entry.documentId);

    if (entry.operation == SyncOperation.delete) {
      await docRef.delete();
      return;
    }

    // Parse payload
    final Map<String, dynamic> payload = jsonDecode(entry.payload);
    final remoteDoc = await docRef.get();

    if (remoteDoc.exists) {
      final remoteData = remoteDoc.data();
      if (remoteData != null && remoteData['updatedAt'] != null) {
        final remoteUpdatedAt = DateTime.parse(remoteData['updatedAt']);
        final localUpdatedAt = DateTime.parse(payload['updatedAt']);

        // Conflict Resolution: Last-Write-Wins based on updatedAt
        if (remoteUpdatedAt.isAfter(localUpdatedAt)) {
          // Remote is newer, update local database instead of overwriting remote
          await _updateLocalRecord(entry.collection, entry.documentId, remoteData);
          return;
        }
      }
    }

    // Local is newer (or no remote exists), overwrite remote
    await docRef.set(payload);
  }

  /// Download remote updates from Firestore to local Hive cache.
  Future<void> downloadUpdates() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    final results = await _connectivity.checkConnectivity();
    final hasConnection = results.any((r) => r != ConnectivityResult.none);
    if (!hasConnection) return;

    final userId = currentUser.uid;

    // 1. Download Categories
    final categoriesSnapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection(AppConstants.categoriesCollection)
        .get();

    final catRepo = getIt<ICategoryRepository>();
    for (final doc in categoriesSnapshot.docs) {
      final remoteData = doc.data();
      final catId = doc.id;
      final remoteCat = CategoryModel.fromJson(remoteData);

      final localCat = await catRepo.getById(catId);
      if (localCat == null) {
        await catRepo.create(remoteCat);
      } else if (remoteCat.updatedAt.isAfter(localCat.updatedAt)) {
        await catRepo.update(remoteCat);
      }
    }

    // 2. Download Transactions
    final transactionsSnapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection(AppConstants.transactionsCollection)
        .get();

    final txRepo = getIt<ITransactionRepository>();
    for (final doc in transactionsSnapshot.docs) {
      final remoteData = doc.data();
      final txId = doc.id;
      final remoteTx = TransactionModel.fromJson(remoteData);

      final localTx = await txRepo.getById(txId);
      if (localTx == null) {
        await txRepo.create(remoteTx);
      } else if (remoteTx.updatedAt.isAfter(localTx.updatedAt)) {
        await txRepo.update(remoteTx);
      }
    }
  }

  Future<void> _updateLocalRecord(
    String collection,
    String documentId,
    Map<String, dynamic> data,
  ) async {
    if (collection == AppConstants.categoriesCollection) {
      final cat = CategoryModel.fromJson(data);
      await getIt<ICategoryRepository>().update(cat);
    } else if (collection == AppConstants.transactionsCollection) {
      final tx = TransactionModel.fromJson(data);
      await getIt<ITransactionRepository>().update(tx);
    }
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
