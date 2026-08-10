import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/core/data/local_database.dart';
import 'package:numer_app/core/data/storage.dart';

import '../habit_dates.dart';
import '../models/habit.dart';
import '../models/habit_progress.dart';
import 'habit_local.dart';
import 'habit_store.dart';

// what was done on a day
mixin HabitLog on HabitStore {
  Future<void> toggleCompletion({
    required String userId,
    required Habit habit,
    required DateTime date,
    required bool completed,
    double? value,
  }) => inTurn(() async {
    final day = date.startOfDay;
    if (day.isBefore(habit.startDate.startOfDay)) return;
    if (stored(userId, habit.id) == null) return;
    final given = value ?? 0;
    // some progress is kept even when the target is not reached
    var amount = completed || given > 0 ? value ?? 1.0 : 0.0;
    double? manual;
    if (habit.type == HabitType.time) {
      // the next session would bring back studied time that was taken away
      final studied = await studiedSeconds(habit, day);
      amount = max(amount, studied.toDouble());
      manual = amount > 0 ? amount - studied : null;
    }
    if (!isOpenFor(userId)) return;
    await writeDay(userId, habit, day, amount, manual: manual);
    await recalculateStreak(userId, habit);
  });

  // zero takes the day back
  @protected
  Future<void> writeDay(
    String uid,
    Habit habit,
    DateTime day,
    double amount, {
    double? manual,
  }) async {
    final key = dateKey(day);
    final id = '${habit.id}_$key';
    final existing = LocalDatabase.instance.getHabitHistoryById(id);
    final wasLogged = existing != null && !existing.deleted;
    final before = wasLogged ? existing.value ?? 0 : 0.0;
    await Storage.putHabitHistory(
      LocalHabitHistory(
        id: id,
        uid: uid,
        habitId: habit.id,
        dateKey: key,
        completedAtMs: day.millisecondsSinceEpoch,
        updatedAtMs: now(),
        note: existing?.note,
        value: amount,
        manualValue: manual,
        deleted: amount <= 0,
        version: (existing?.version ?? 0) + 1,
      ),
    );
    final local = stored(uid, habit.id);
    if (local == null) return;
    final change =
        (habit.isMet(amount) ? 1 : 0) - (habit.isMet(before) ? 1 : 0);
    final days = decodeHabitDays(local.last7Json);
    if (amount > 0) {
      days[key] = amount;
    } else {
      days.remove(key);
    }
    local
      ..totalCompletions = max(0, local.totalCompletions + change)
      ..last7Json = jsonEncode(days);
    await save(uid, local);
  }

  @protected
  Future<double> studiedSeconds(Habit habit, DateTime day) async {
    if (habit.connectedCourseIds.isEmpty) return 0;
    final seconds = await Storage.secondsByCourseBetween(day, day.addDays(1));
    return habit.connectedCourseIds.fold<double>(
      0,
      (sum, id) => sum + (seconds[id] ?? 0),
    );
  }
}
