import 'dart:math';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/local_database.dart';

import '../habit_dates.dart';
import '../models/habit.dart';
import '../models/habit_progress.dart';
import 'habit_log.dart';

// studying a course moves the habits that are connected to it
mixin HabitCourseSync on HabitLog {
  // as that day knows them, an edited habit may have been of another type
  Future<List<Habit>> _connected(
    String uid,
    String courseId,
    HabitType type,
    DateTime day,
  ) async => [
    for (final habit in await getHabits(uid))
      if (habit.ruleOn(day).type == type &&
          habit.connectedCourseIds.contains(courseId))
        habit.asOf(day),
  ];

  ({double amount, double? manual}) _logged(Habit habit, DateTime day) {
    final entry = LocalDatabase.instance.getHabitHistoryById(
      '${habit.id}_${dateKey(day)}',
    );
    if (entry == null || entry.deleted) return (amount: 0, manual: null);
    return (amount: entry.value ?? 0, manual: entry.manualValue);
  }

  // any session finishes a yes or no habit
  Future<void> updateHabitProgressFromCourse({
    required String userId,
    required String courseId,
    required DateTime date,
    required int deltaSeconds,
  }) => inTurn(() async {
    if (deltaSeconds == 0) return;
    final day = date.startOfDay;
    for (final habit in await _connected(
      userId,
      courseId,
      HabitType.yesNo,
      day,
    )) {
      if (!habit.isScheduledFor(day)) continue;
      if (habit.isMet(_logged(habit, day).amount)) continue;
      if (!isOpenFor(userId)) return;
      await writeDay(userId, habit, day, habit.targetValue, manual: 0);
      await recalculateStreak(userId, habit.id);
    }
    changed();
  });

  Future<void> checkAndRevertHabitCompletion(
    String userId,
    String courseId,
    DateTime date,
  ) => inTurn(() async {
    final day = date.startOfDay;
    for (final habit in await _connected(
      userId,
      courseId,
      HabitType.yesNo,
      day,
    )) {
      final (:amount, :manual) = _logged(habit, day);
      // a mark made by hand stays, an older entry does not say who made it
      if (amount <= 0 || (manual ?? 0) > 0) continue;
      // another connected course may still hold it
      if (await studiedSeconds(habit.connectedCourseIds, day) > 0) continue;
      if (!isOpenFor(userId)) return;
      await writeDay(userId, habit, day, 0);
      await recalculateStreak(userId, habit.id);
    }
  });

  Future<void> syncTimeHabitsForCourse(
    String userId,
    String courseId,
    DateTime date, {
    double? knownDelta,
  }) => inTurn(() async {
    for (final habit in await _connected(
      userId,
      courseId,
      HabitType.time,
      date,
    )) {
      if (!habit.isScheduledFor(date)) continue;
      await _syncTime(userId, habit, date, knownDelta);
    }
  });

  Future<void> syncTimeHabitProgress(
    String userId,
    Habit habit,
    DateTime date, {
    double? knownDelta,
  }) => inTurn(() => _syncTime(userId, habit.asOf(date), date, knownDelta));

  Future<void> _syncTime(
    String uid,
    Habit habit,
    DateTime date,
    double? knownDelta,
  ) async {
    if (habit.type != HabitType.time) return;
    final day = date.startOfDay;
    final (:amount, :manual) = _logged(habit, day);
    final studied = await studiedSeconds(habit.connectedCourseIds, day);
    if (!isOpenFor(uid)) return;
    // older entries do not say how much was typed in, so it is what sessions do not explain
    final typed = amount <= 0
        ? 0.0
        : manual ?? max(0.0, amount - (studied - (knownDelta ?? 0)));
    final total = typed + studied;
    if (total <= 0 && amount <= 0) return;
    await writeDay(uid, habit, day, total, manual: typed);
    await recalculateStreak(uid, habit.id);
  }
}
