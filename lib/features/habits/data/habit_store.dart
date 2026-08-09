import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/local_database.dart';
import 'package:numer_app/core/data/storage.dart';

import '../models/habit.dart';
import '../models/habit_progress.dart';
import 'habit_local.dart';
import 'habit_streaks.dart';

// what every part of the habit service shares: the streams, the write lock and the streaks
abstract class HabitStore {
  final _changes = StreamController<void>.broadcast();
  Future<void> _lastWrite = Future.value();

  Stream<void> get historyUpdates => _changes.stream;

  @protected
  void changed() => _changes.add(null);

  @protected
  int now() => DateTime.now().millisecondsSinceEpoch;

  // sign-out closes the storage and the next account opens its own
  @protected
  bool isOpenFor(String uid) => LocalDatabase.instance.currentUid == uid;

  // one write after another, a failed one does not stop the next
  @protected
  Future<T> inTurn<T>(Future<T> Function() write) async {
    final previous = _lastWrite;
    final done = Completer<void>();
    _lastWrite = done.future;
    await previous;
    try {
      return await write();
    } finally {
      done.complete();
    }
  }

  @protected
  Future<bool> save(String uid, LocalHabit habit) async {
    if (!isOpenFor(uid)) return false;
    habit
      ..dirty = true
      ..updatedAtMs = now();
    await Storage.putHabit(habit);
    return true;
  }

  @protected
  LocalHabit? stored(String uid, String id) {
    if (!isOpenFor(uid)) return null;
    final habit = Storage.getHabitById(id);
    return habit == null || habit.deleted ? null : habit;
  }

  Stream<List<Habit>> habitsStream(String userId) =>
      _stream((habit) => !habit.archived);

  Stream<List<Habit>> archivedHabitsStream(String userId) =>
      _stream((habit) => habit.archived);

  Stream<List<Habit>> _stream(bool Function(LocalHabit) belongs) {
    final controller = StreamController<List<Habit>>();
    void emit() {
      // sign out closes storage before the last listener is gone
      if (LocalDatabase.instance.currentUid == null) return;
      if (controller.isClosed) return;
      controller.add(sortedHabits(Storage.getHabitsFromCache().where(belongs)));
    }

    emit();
    final changes = historyUpdates.listen((_) => emit());
    controller.onCancel = () {
      changes.cancel();
      controller.close();
    };
    return controller.stream;
  }

  // the week start setting, read at each use
  bool Function() startsOnMonday = () => true;

  Future<List<Habit>> getHabits(String userId) async =>
      sortedHabits(Storage.getHabitsFromCache().where((h) => !h.archived));

  Future<void> recalculateStreak(String userId, Habit habit) async {
    if (!isOpenFor(userId)) return;
    final done = <String>{};
    for (final entry in Storage.getHabitHistoryFromCache(habit.id)) {
      final day = DateTime.tryParse(entry.dateKey);
      if (day == null) continue;
      final rule = habit.getRuleForDate(day);
      if (isHabitMet(entry.value ?? 1, rule.targetValue, rule.comparator)) {
        done.add(entry.dateKey);
      }
    }
    final streaks = habitStreaks(
      habit,
      done,
      DateTime.now().startOfDay,
      mondayFirst: startsOnMonday(),
    );
    final local = stored(userId, habit.id);
    if (local != null) {
      local
        ..currentStreak = streaks.current
        ..longestStreak = streaks.longest;
      await save(userId, local);
    }
    changed();
  }
}
