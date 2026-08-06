import 'dart:async';

import 'package:hive/hive.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_enums.dart';
import '../../domain/repositories/i_category_repository.dart';
import '../models/category_model.dart';

/// Local implementation of [ICategoryRepository] backed by Hive.
class CategoryLocalRepository implements ICategoryRepository {
  CategoryLocalRepository()
      : _box = Hive.box<CategoryModel>(AppConstants.categoriesBox);

  final Box<CategoryModel> _box;

  // ── Streams ───────────────────────────────────────────────────────────────

  @override
  Stream<List<CategoryModel>> watchByKind(CategoryKind kind) {
    // Use a regular (non-broadcast) StreamController so the initial snapshot is
    // emitted inside onListen and is never dropped before a subscriber attaches.
    late StreamController<List<CategoryModel>> controller;
    StreamSubscription<BoxEvent>? subscription;

    controller = StreamController<List<CategoryModel>>(
      onListen: () {
        controller.add(_byKindSorted(kind));
        subscription = _box.watch().listen((_) {
          if (!controller.isClosed) {
            controller.add(_byKindSorted(kind));
          }
        });
      },
      onCancel: () {
        subscription?.cancel();
        subscription = null;
      },
    );

    return controller.stream;
  }

  // ── One-shot queries ──────────────────────────────────────────────────────

  @override
  Future<List<CategoryModel>> getAll() async {
    return _box.values.where((c) => !c.isDeleted).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  @override
  Future<CategoryModel?> getById(String id) async => _box.get(id);

  // ── Writes ────────────────────────────────────────────────────────────────

  @override
  Future<CategoryModel> create(CategoryModel category) async {
    await _box.put(category.id, category);
    return category;
  }

  @override
  Future<CategoryModel> update(CategoryModel category) async {
    final updated = category.copyWith(
      updatedAt: DateTime.now(),
    );
    await _box.put(updated.id, updated);
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    final existing = _box.get(id);
    if (existing == null) return;
    if (existing.isDefault) {
      throw StateError('Cannot delete a default category: ${existing.name}');
    }
    await _box.put(
      id,
      existing.copyWith(
        isDeleted: true,
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> reorder(List<CategoryModel> ordered) async {
    final updates = <String, CategoryModel>{};
    for (int i = 0; i < ordered.length; i++) {
      updates[ordered[i].id] = ordered[i].copyWith(sortOrder: i);
    }
    await _box.putAll(updates);
  }

  // ── Sync helpers ──────────────────────────────────────────────────────────

  @override
  Future<List<CategoryModel>> getUnsynced() async {
    return [];
  }

  @override
  Future<void> markSynced(List<String> ids) async {
    // No-op for local repo; sync engine manages queue.
  }

  @override
  Future<bool> isSeeded() async {
    return _box.isNotEmpty;
  }

  // ── Private helpers ────────────────────────────────────────────────────────

  List<CategoryModel> _byKindSorted(CategoryKind kind) {
    return _box.values
        .where((c) => !c.isDeleted && c.kind == kind)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }
}
