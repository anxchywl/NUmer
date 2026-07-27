import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/local_database.dart';
import 'package:numer_app/core/data/storage.dart';

import '../models/habit.dart';
import 'habit_local.dart';
import 'habit_store.dart';

const maxHabits = 100;

class HabitLimitReached implements Exception {
  const HabitLimitReached();
}

// what a removed or reset habit needs to come back
class HabitBackup {
  const HabitBackup._(this._stats, this._entries);

  final LocalHabitStats _stats;
  final List<LocalHabitHistory> _entries;
}

typedef LocalHabitStats = ({
  int total,
  int current,
  int longest,
  String days,
  bool archived,
});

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

  Future<HabitBackup?> deleteHabit(String userId, String habitId) =>
      inTurn(() async {
        final local = stored(userId, habitId);
        if (local == null) return null;
        final backup = _backUp(local);
        local.deleted = true;
        await save(userId, local);
        for (final entry in Storage.getHabitHistoryFromCache(habitId)) {
          if (!isOpenFor(userId)) return null;
          entry
            ..deleted = true
            ..dirty = true
            ..updatedAtMs = now();
          await Storage.putHabitHistory(entry);
        }
        changed();
        return backup;
      });

  Future<HabitBackup?> resetHabitProgress(String userId, String habitId) =>
      inTurn(() async {
        final local = stored(userId, habitId);
        if (local == null) return null;
        final backup = _backUp(local);
        final box = LocalDatabase.instance.habitHistoryBox;
        await box.deleteAll([for (final entry in backup._entries) entry.id]);
        local
          ..totalCompletions = 0
          ..currentStreak = 0
          ..longestStreak = 0
          ..last7Json = '{}'
          ..resetAtMs = now()
          ..resetPending = true;
        await save(userId, local);
        changed();
        return backup;
      });

  HabitBackup _backUp(LocalHabit habit) => HabitBackup._(
    (
      total: habit.totalCompletions,
      current: habit.currentStreak,
      longest: habit.longestStreak,
      days: habit.last7Json,
      archived: habit.archived,
    ),
    [
      for (final entry in Storage.getHabitHistoryFromCache(habit.id))
        _copy(entry, entry.updatedAtMs),
    ],
  );

  // everything is written as new, so it wins over the removal wherever that already went
  Future<void> restoreHabit(
    String userId,
    String habitId,
    HabitBackup backup,
  ) => inTurn(() async {
    if (!isOpenFor(userId)) return;
    final local = Storage.getHabitById(habitId);
    if (local == null) return;
    final logged = {
      for (final entry in Storage.getHabitHistoryFromCache(habitId))
        entry.dateKey: entry.value ?? 0,
    };
    final (:total, :current, :longest, :days, :archived) = backup._stats;
    local
      ..deleted = false
      ..archived = archived
      ..totalCompletions = total
      ..currentStreak = current
      ..longestStreak = longest
      // a day logged after the reset stays as it is
      ..last7Json = jsonEncode({...decodeHabitDays(days), ...logged});
    if (!await save(userId, local)) return;
    for (final entry in backup._entries) {
      if (logged.containsKey(entry.dateKey)) continue;
      if (!isOpenFor(userId)) return;
      await Storage.putHabitHistory(_copy(entry, now()));
    }
    await recalculateStreak(userId, habitOf(local));
  });

  LocalHabitHistory _copy(LocalHabitHistory entry, int updatedAtMs) =>
      LocalHabitHistory(
        id: entry.id,
        uid: entry.uid,
        habitId: entry.habitId,
        dateKey: entry.dateKey,
        completedAtMs: entry.completedAtMs,
        updatedAtMs: updatedAtMs,
        note: entry.note,
        value: entry.value,
        manualValue: entry.manualValue,
        version: entry.version + 1,
      );
}
