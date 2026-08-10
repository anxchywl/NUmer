import 'dart:math';

import 'package:numer_app/core/data/calendar_days.dart';

import '../habit_dates.dart';
import '../models/habit.dart';
import '../models/habit_progress.dart';
import 'habit_streaks.dart';

const _window = 30;

Set<String> habitDoneKeys(Habit habit) => {
  for (final MapEntry(:key, :value) in habit.last7.entries)
    if (habit.isMet(value)) key,
};

// the part of the last thirty days that was kept, null while nothing was due
double? habitKept(Habit habit, DateTime today, {required bool mondayFirst}) {
  final from = today.addDays(1 - _window);
  final (due, done) = habit.frequencyType == HabitFrequencyType.repeatsInPeriod
      ? _periods(habit, from, today, mondayFirst)
      : _days(habit, from, today);
  return due == 0 ? null : done / due;
}

(int, int) _days(Habit habit, DateTime from, DateTime today) {
  var due = 0;
  var done = 0;
  for (var day = from; !day.isAfter(today); day = day.addDays(1)) {
    if (!habit.isScheduledFor(day)) continue;
    final isDone = habit.isDoneOn(day);
    // today is still open
    if (day == today && !isDone) continue;
    due++;
    if (isDone) done++;
  }
  return (due, done);
}

// whole periods that ended in the window, a goal cannot be passed
(int, int) _periods(
  Habit habit,
  DateTime from,
  DateTime today,
  bool mondayFirst,
) {
  final period = habit.frequencyPeriod;
  final goal = habit.frequencyGoal ?? 1;
  final keys = habitDoneKeys(habit);
  final began = habit.startDate.startOfDay;
  final ended = habit.endDate?.startOfDay.addDays(1);
  final until = ended != null && ended.isBefore(today) ? ended : today;
  var due = 0;
  var done = 0;
  var start = periodStart(period, from, mondayFirst: mondayFirst);
  while (start.isBefore(until)) {
    final next = nextPeriod(period, start);
    if (!start.isBefore(began) && !next.isAfter(until)) {
      var count = 0;
      for (var day = start; day.isBefore(next); day = day.addDays(1)) {
        if (keys.contains(dateKey(day))) count++;
      }
      due += goal;
      done += min(goal, count);
    }
    start = next;
  }
  return (due, done);
}
