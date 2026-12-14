import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'package:numer_app/core/data/entities/habit_category_entity.dart';
import 'package:numer_app/core/data/storage/local_database.dart';

import '../models/habit_category.dart';
import 'habit_store.dart';

// the user's own categories, in the order they were made
mixin HabitCategories on HabitStore {
  LocalDatabase get _db => LocalDatabase.instance;

  Stream<List<HabitCategory>> getCategories(String uid) => Stream.multi((out) {
    if (!isOpenFor(uid)) return out.closeSync();
    void tell() {
      if (isOpenFor(uid)) out.add(_all().map(_categoryOf).toList());
    }

    tell();
    // a pull writes them too
    final changes = _db.habitCategoryChanges().listen((_) => tell());
    out.onCancel = changes.cancel;
  });

  List<LocalHabitCategory> _all() =>
      _db.habitCategories().toList()..sort((a, b) {
        final byTime = a.createdAtMs.compareTo(b.createdAtMs);
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });

  Future<void> createCategory(String uid, HabitCategory category) =>
      inTurn(() async {
        if (!isOpenFor(uid)) return;
        // two made at once keep their order
        final after = (_all().lastOrNull?.createdAtMs ?? 0) + 1;
        await _db.putHabitCategory(
          LocalHabitCategory(
            id: category.id,
            uid: uid,
            updatedAtMs: now(),
            name: category.name,
            colorValue: category.color.toARGB32(),
            iconCodePoint: category.iconCodePoint,
            createdAtMs: max(now(), after),
          ),
        );
      });

  Future<void> deleteCategory(String uid, String categoryId) =>
      inTurn(() async {
        if (!isOpenFor(uid)) return;
        final category = _db.getHabitCategoryById(categoryId);
        if (category == null) return;
        category
          ..deleted = true
          ..dirty = true
          ..updatedAtMs = now();
        await _db.putHabitCategory(category);
      });
}

HabitCategory _categoryOf(LocalHabitCategory local) => HabitCategory(
  id: local.id,
  name: local.name,
  color: Color(local.colorValue),
  iconCodePoint: local.iconCodePoint,
);
