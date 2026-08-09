import 'package:numer_app/core/data/calendar_days.dart';

import '../habit_dates.dart';
import '../models/habit.dart';

typedef HabitStreaks = ({int current, int longest});

DateTime? _parseKey(String key) {
  final parts = key.split('-').map(int.tryParse).toList();
  if (parts.length != 3 || parts.contains(null)) return null;
  return DateTime(parts[0]!, parts[1]!, parts[2]!);
}

// the keys are the days on which the habit was done
HabitStreaks habitStreaks(
  Habit habit,
  Set<String> doneKeys,
  DateTime today, {
  bool mondayFirst = true,
}) {
  final days = [for (final key in doneKeys) ?_parseKey(key)]..sort();
  var start = habit.startDate.startOfDay;
  // days logged before the start still count
  if (days.isNotEmpty && days.first.isBefore(start)) start = days.first;
  final isByPeriod =
      habit.frequencyType == HabitFrequencyType.repeatsInPeriod &&
      habit.frequencyGoal != null;
  return isByPeriod
      ? _periodStreaks(habit, days, start, today, mondayFirst)
      : _dayStreaks(habit, doneKeys, start, today);
}

HabitStreaks _dayStreaks(
  Habit habit,
  Set<String> doneKeys,
  DateTime start,
  DateTime today,
) {
  var run = 0;
  var longest = 0;
  for (var day = start; !day.isAfter(today); day = day.addDays(1)) {
    if (!habit.isScheduledFor(day)) continue;
    if (doneKeys.contains(dateKey(day))) {
      run++;
      if (run > longest) longest = run;
    } else if (day != today) {
      // today is still open
      run = 0;
    }
  }
  return (current: run, longest: longest);
}

HabitStreaks _periodStreaks(
  Habit habit,
  List<DateTime> days,
  DateTime start,
  DateTime today,
  bool mondayFirst,
) {
  final period = habit.frequencyPeriod;
  final goal = habit.frequencyGoal ?? 1;
  final counts = <DateTime, int>{};
  for (final day in days) {
    final first = periodStart(period, day, mondayFirst: mondayFirst);
    counts[first] = (counts[first] ?? 0) + 1;
  }
  final ended = habit.endDate?.startOfDay;
  final isOver = ended != null && ended.isBefore(today);
  final now = periodStart(
    period,
    isOver ? ended : today,
    mondayFirst: mondayFirst,
  );
  // the last period is judged only when it was a whole one
  final isOpen = !isOver || nextPeriod(period, now).isAfter(ended.addDays(1));
  var run = 0;
  var longest = 0;
  var at = periodStart(period, start, mondayFirst: mondayFirst);
  while (!at.isAfter(now)) {
    if ((counts[at] ?? 0) >= goal) {
      run++;
      if (run > longest) longest = run;
    } else if (at != now || !isOpen) {
      run = 0;
    }
    at = nextPeriod(period, at);
  }
  return (current: run, longest: longest);
}

DateTime periodStart(
  HabitPeriod? period,
  DateTime day, {
  bool mondayFirst = true,
}) => switch (period) {
  HabitPeriod.week => day.addDays(
    -(mondayFirst ? day.weekday - 1 : day.weekday % 7),
  ),
  HabitPeriod.month => DateTime(day.year, day.month),
  HabitPeriod.year => DateTime(day.year),
  null => day.startOfDay,
};

DateTime nextPeriod(HabitPeriod? period, DateTime start) => switch (period) {
  HabitPeriod.week => start.addDays(7),
  HabitPeriod.month => DateTime(start.year, start.month + 1),
  HabitPeriod.year => DateTime(start.year + 1),
  null => start.addDays(1),
};
