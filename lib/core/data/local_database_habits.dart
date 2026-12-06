part of 'local_database.dart';

extension LocalDatabaseHabits on LocalDatabase {
  // habit crud
  Iterable<LocalHabit> habits({bool includeDeleted = false}) {
    final values = _habitsBox?.values ?? const Iterable.empty();
    if (includeDeleted) return values;
    return values.where((h) => !h.deleted);
  }

  // a clean habit of an older build is what the server holds, its next change is told from this
  Future<void> _rememberSynced() async {
    final known = {
      for (final habit in habits(includeDeleted: true))
        if (!habit.dirty && habit.syncedJson == null)
          habit.id: habit..syncedJson = habitSynced(habit),
    };
    if (known.isNotEmpty) await habitsBox.putAll(known);
  }

  List<LocalHabit> dirtyHabits() =>
      (_habitsBox?.values ?? const Iterable<LocalHabit>.empty())
          .where((h) => h.dirty)
          .toList(growable: false);

  LocalHabit? getHabitById(String id) => _habitsBox?.get(id);

  Future<void> putHabit(LocalHabit habit) async {
    await _habitsBox?.put(habit.id, habit);
  }

  Box<LocalHabit> get habitsBox =>
      _habitsBox ?? (throw StateError('Habits box not opened'));

  // habit history crud
  Iterable<LocalHabitHistory> habitHistory({bool includeDeleted = false}) {
    final values = _habitHistoryBox?.values ?? const Iterable.empty();
    if (includeDeleted) return values;
    return values.where((h) => !h.deleted);
  }

  Iterable<LocalHabitHistory> habitHistoryForHabit(
    String habitId, {
    bool includeDeleted = false,
  }) {
    return habitHistory(
      includeDeleted: includeDeleted,
    ).where((h) => h.habitId == habitId);
  }

  List<LocalHabitHistory> dirtyHabitHistory() =>
      (_habitHistoryBox?.values ?? const Iterable<LocalHabitHistory>.empty())
          .where((h) => h.dirty)
          .toList(growable: false);

  LocalHabitHistory? getHabitHistoryById(String id) =>
      _habitHistoryBox?.get(id);

  Future<void> putHabitHistory(LocalHabitHistory entry) async {
    await _habitHistoryBox?.put(entry.id, entry);
  }

  Box<LocalHabitHistory> get habitHistoryBox =>
      _habitHistoryBox ?? (throw StateError('Habit History box not opened'));

  // the categories the user made
  Iterable<LocalHabitCategory> habitCategories() =>
      (_habitCategoriesBox?.values ??
              const Iterable<LocalHabitCategory>.empty())
          .where((c) => !c.deleted);

  Stream<void> habitCategoryChanges() =>
      _habitCategoriesBox?.watch() ?? const Stream.empty();

  List<LocalHabitCategory> dirtyHabitCategories() =>
      (_habitCategoriesBox?.values ??
              const Iterable<LocalHabitCategory>.empty())
          .where((c) => c.dirty)
          .toList(growable: false);

  LocalHabitCategory? getHabitCategoryById(String id) =>
      _habitCategoriesBox?.get(id);

  Future<void> putHabitCategory(LocalHabitCategory category) async {
    await _habitCategoriesBox?.put(category.id, category);
  }

  // up to 1.0.3 they were one list on the device and never sent
  Future<void> _moveOldCategories(String uid) async {
    const key = 'habit_categories_v1';
    final old = getMeta(key);
    if (old is! List) return;
    final now = _now();
    for (final (index, one) in old.whereType<Map>().indexed) {
      final (id, name) = (one['id'], one['name']);
      if (id is! String || id.isEmpty || name is! String) continue;
      if (getHabitCategoryById(id) != null) continue;
      final (color, icon) = (one['color'], one['iconCodePoint']);
      await putHabitCategory(
        LocalHabitCategory(
          id: id,
          uid: uid,
          updatedAtMs: now,
          name: name,
          colorValue: color is int ? color : 0xFF000000,
          iconCodePoint: icon is int ? icon : 0xe237,
          createdAtMs: now + index,
        ),
      );
    }
    await clearMetaKey(key);
  }
}
