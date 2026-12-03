import 'dart:math';

import 'package:numer_app/core/data/calendar_days.dart';

import '../habit_dates.dart';
import '../models/habit.dart';
import '../models/habit_rule.dart';

typedef HabitStreaks = ({int current, int longest});

// the keys are the days on which the habit was done
HabitStreaks habitStreaks(
  Habit habit,
  Set<String> doneKeys,
  DateTime today, {
  bool mondayFirst = true,
}) {
  final days = [for (final key in doneKeys) ?DateTime.tryParse(key)]..sort();
  var start = habit.startDate.startOfDay;
  // days logged before the start still count
  if (days.isNotEmpty && days.first.isBefore(start)) start = days.first;
  final walk = _Walk(habit, doneKeys, start, today, mondayFirst);
  // counted in what the habit asks for today, days or periods
  final rule = habit.ruleOn(today);
  return rule.isByPeriod ? walk.periods(rule.period, days) : walk.days();
}

class _Walk {
  _Walk(this.habit, this.doneKeys, this.start, this.today, this.mondayFirst);

  final Habit habit;
  final Set<String> doneKeys;
  final DateTime start;
  final DateTime today;
  final bool mondayFirst;
  int _run = 0;
  int _longest = 0;

  void _keep() => _longest = max(_longest, ++_run);
  void _break() => _run = 0;

  bool _isDone(DateTime day) => doneKeys.contains(dateKey(day));

  HabitStreaks days() {
    for (var day = start; !day.isAfter(today); day = day.addDays(1)) {
      if (!habit.isScheduledFor(day)) continue;
      if (_isDone(day)) _keep();
      if (_isMissed(day)) _break();
    }
    return (current: _run, longest: _longest);
  }

  // today is still open unless its limit is passed, and a period is judged on its last day
  bool _isMissed(DateTime day) {
    final rule = habit.ruleOn(day);
    if (day == today && !rule.isLimit) return false;
    if (!rule.isByPeriod) return !_isDone(day);
    final first = periodStart(rule.period, day, mondayFirst: mondayFirst);
    if (nextPeriod(rule.period, first) != day.addDays(1)) return false;
    // one that began or changed halfway is not judged
    if (first.isBefore(start) || !_isAlike(habit.ruleOn(first), rule)) {
      return false;
    }
    var done = 0;
    for (var at = first; !at.isAfter(day); at = at.addDays(1)) {
      if (_isDone(at)) done++;
    }
    return done < rule.goalOn(day)!;
  }

  static bool _isAlike(HabitRule a, HabitRule b) =>
      a.isByPeriod && a.period == b.period;

  HabitStreaks periods(HabitPeriod period, List<DateTime> days) {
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
    var at = periodStart(period, start, mondayFirst: mondayFirst);
    while (!at.isAfter(now)) {
      final next = nextPeriod(period, at);
      final (:goal, :isMissed) = _asked(period, at, next);
      final count = counts[at] ?? 0;
      if (goal == null ? count > 0 && !isMissed : count >= goal) {
        _keep();
      } else if (isMissed && (at != now || !isOpen)) {
        _break();
      }
      at = next;
    }
    return (current: _run, longest: _longest);
  }

  // what a period was asked, one without a goal of its own by its days
  ({int? goal, bool isMissed}) _asked(
    HabitPeriod period,
    DateTime from,
    DateTime to,
  ) {
    if (habit.previousRules.isEmpty) {
      return (goal: habit.rule.goalOn(from), isMissed: true);
    }
    int? goal;
    var isWhole = true;
    var isMissed = false;
    for (var day = from; day.isBefore(to); day = day.addDays(1)) {
      final rule = habit.ruleOn(day);
      if (rule.isByPeriod && rule.period == period) {
        // the easier of two goals, an edit takes nothing away
        final asked = rule.goalOn(day)!;
        goal = min(goal ?? asked, asked);
        continue;
      }
      isWhole = false;
      if (day.isBefore(today) && habit.isScheduledFor(day) && _isMissed(day)) {
        isMissed = true;
      }
    }
    return (goal: goal, isMissed: goal == null ? isMissed : isWhole);
  }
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
