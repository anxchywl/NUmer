import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:numer_app/core/data/storage.dart';

import '../models/habit.dart';
import 'habit_local.dart';
import 'habit_store.dart';

const maxHabits = 100;

class HabitLimitReached implements Exception {
  const HabitLimitReached();
}

// adding, editing, ordering, archiving and removing habits
mixin HabitLibrary on HabitStore {
  // creates a habit without an id, any other keeps its place, state and history
  Future<Habit?> createHabit(String userId, Habit habit) => inTurn(() async {
    if (!isOpenFor(userId)) return null;
    if (habit.id.isNotEmpty) return _update(userId, habit);
    final current = await getHabits(userId);
    if (current.length >= maxHabits) throw const HabitLimitReached();
    final last = current.fold(-1, (most, h) => max(most, h.sortOrder));
    final created = habit.copyWith(id: newHabitId(userId), sortOrder: last + 1);
    if (!isOpenFor(userId)) return null;
    await Storage.putHabit(newLocalHabit(userId, created, now()));
    await recalculateStreak(userId, created);
    return created;
  });

  @protected
  String newHabitId(String uid) => FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('habits')
      .doc()
      .id;

  Future<Habit?> _update(String uid, Habit habit) async {
    final local = stored(uid, habit.id);
    // removed on another device while its sheet was open
    if (local == null) return null;
    local
      ..name = habit.name
      ..colorValue = habit.color.toARGB32()
      ..iconCodePoint = habit.iconCodePoint
      ..iconFamily = habit.iconFamily
      ..iconPackage = habit.iconPackage
      ..category = habit.category
      ..typeIndex = habit.type.index
      ..targetValue = habit.targetValue
      ..unit = habit.unit
      ..comparatorIndex = habit.comparator.index
      ..frequencyTypeIndex = habit.frequencyType.index
      ..weekDays = habit.weekDays.toList()
      ..intervalDays = habit.intervalDays
      ..frequencyPeriodIndex = habit.frequencyPeriod?.index
      ..frequencyGoal = habit.frequencyGoal
      ..startDateMs = habit.startDate.millisecondsSinceEpoch
      ..endDateMs = habit.endDate?.millisecondsSinceEpoch
      ..connectedCourseIds = habit.connectedCourseIds;
    await save(uid, local);
    await recalculateStreak(uid, habit);
    return habitOf(local);
  }

  Future<void> archiveHabit(String userId, String habitId) =>
      _setArchived(userId, habitId, true);

  Future<void> unarchiveHabit(String userId, String habitId) =>
      _setArchived(userId, habitId, false);

  Future<void> _setArchived(String uid, String id, bool archived) =>
      inTurn(() async {
        final local = stored(uid, id);
        if (local == null || local.archived == archived) return;
        local.archived = archived;
        await save(uid, local);
        await recalculateStreak(uid, habitOf(local));
      });

  // habits that are not named, such as ones a sync just brought, follow the named ones
  Future<void> setHabitOrder(String userId, List<String> ids) =>
      inTurn(() async {
        final habits = await getHabits(userId);
        final known = {for (final habit in habits) habit.id};
        final named = ids.where(known.contains).toSet();
        final order = [
          ...named,
          for (final habit in habits)
            if (!named.contains(habit.id)) habit.id,
        ];
        for (final (index, id) in order.indexed) {
          final local = stored(userId, id);
          if (local == null || local.sortOrder == index) continue;
          local.sortOrder = index;
          await save(userId, local);
        }
        changed();
      });

  // true once the habit is deleted
  Future<bool> deleteHabit(String userId, String habitId) => inTurn(() async {
    final local = stored(userId, habitId);
    if (local == null) return false;
    local.deleted = true;
    await save(userId, local);
    for (final entry in Storage.getHabitHistoryFromCache(habitId)) {
      if (!isOpenFor(userId)) return false;
      entry
        ..deleted = true
        ..dirty = true
        ..updatedAtMs = now();
      await Storage.putHabitHistory(entry);
    }
    changed();
    return true;
  });
}
