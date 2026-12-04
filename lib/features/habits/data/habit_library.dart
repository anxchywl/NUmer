import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/storage.dart';

import '../models/habit.dart';
import '../models/habit_progress.dart';
import 'habit_course_sync.dart';
import 'habit_edit.dart';
import 'habit_facts.dart';
import 'habit_local.dart';

const maxHabits = 100;

class HabitLimitReached implements Exception {
  const HabitLimitReached();
}

// adding, editing, ordering, archiving and removing habits
mixin HabitLibrary on HabitCourseSync {
  Future<Habit?> createHabit(String userId, Habit habit) => inTurn(() async {
    if (!isOpenFor(userId)) return null;
    final current = await getHabits(userId);
    if (current.length >= maxHabits) throw const HabitLimitReached();
    final last = current.fold(-1, (most, h) => max(most, h.sortOrder));
    final created = habit.copyWith(id: newHabitId(userId), sortOrder: last + 1);
    if (!isOpenFor(userId)) return null;
    await Storage.putHabit(newLocalHabit(userId, created, now()));
    await recalculateStreak(userId, created.id);
    await countStudiedToday(userId, created.id);
    return created;
  });

  @protected
  String newHabitId(String uid) => FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('habits')
      .doc()
      .id;

  // the form shows the habit as it was before, a sync may have changed it since
  Future<Habit?> editHabit(
    String userId, {
    required Habit before,
    required Habit after,
  }) => inTurn(() async {
    final local = stored(userId, before.id);
    // removed on another device while its sheet was open
    if (local == null) return null;
    final today = DateTime.now().startOfDay;
    Habit edit(Habit now) => applyHabitEdit(now, before, after, today);
    await _keepStudied(userId, habitOf(local), edit(habitOf(local)));
    if (stored(userId, before.id) == null) return null;
    final now = habitOf(local);
    final next = edit(now);
    _write(next, local);
    local.totalCompletions = max(
      0,
      local.totalCompletions +
          habitDoneKeys(next).length -
          habitDoneKeys(now).length,
    );
    await save(userId, local);
    await recalculateStreak(userId, before.id);
    final known = now.connectedCourseIds.toSet();
    // a day cleared by hand is not marked again by another edit
    if (next.type != now.type || !known.containsAll(next.connectedCourseIds)) {
      await countStudiedToday(userId, before.id);
    }
    return stored(userId, before.id) == null ? null : habitOf(local);
  });

  void _write(Habit habit, LocalHabit local) => local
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
    ..connectedCourseIds = habit.connectedCourseIds
    ..rulesJson = encodeHabitRules(habit.previousRules);

  // time studied in a course that is let go stays in the days it was counted in
  Future<void> _keepStudied(String uid, Habit now, Habit next) async {
    final kept = next.connectedCourseIds.toSet();
    final gone = now.connectedCourseIds.where((id) => !kept.contains(id));
    if (gone.isEmpty) return;
    for (final day in now.loggedDays) {
      if (now.ruleOn(day).type != HabitType.time) continue;
      if (await studiedSeconds(gone, day) <= 0) continue;
      final still = now.connectedCourseIds.where(kept.contains);
      final studied = await studiedSeconds(still, day);
      if (!isOpenFor(uid)) return;
      final amount = now.amountOn(day);
      await writeDay(uid, now, day, amount, manual: max(0, amount - studied));
    }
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
        await recalculateStreak(uid, id);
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
