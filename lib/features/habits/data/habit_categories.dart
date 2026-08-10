import 'dart:async';

import 'package:numer_app/core/data/storage.dart';

import '../models/habit_category.dart';
import 'habit_store.dart';

// the user's own categories stay on the device
mixin HabitCategories on HabitStore {
  final _categories = StreamController<List<HabitCategory>>.broadcast();

  Stream<List<HabitCategory>> getCategories(String uid) {
    unawaited(_load());
    return _categories.stream;
  }

  Future<void> _load() async =>
      _categories.add(await Storage.getHabitCategories());

  Future<void> createCategory(String uid, HabitCategory category) =>
      _change(uid, (current) => [...current, category]);

  Future<void> deleteCategory(String uid, String categoryId) => _change(
    uid,
    (current) => [
      for (final category in current)
        if (category.id != categoryId) category,
    ],
  );

  Future<void> _change(
    String uid,
    List<HabitCategory> Function(List<HabitCategory> current) edit,
  ) => inTurn(() async {
    if (!isOpenFor(uid)) return;
    final next = edit(await Storage.getHabitCategories());
    if (!isOpenFor(uid)) return;
    await Storage.saveHabitCategories(next);
    _categories.add(next);
  });
}
