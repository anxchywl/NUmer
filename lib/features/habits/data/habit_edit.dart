import 'package:numer_app/core/data/calendar_days.dart';

import '../models/habit.dart';
import '../models/habit_progress.dart';
import '../models/habit_rule.dart';

// what the day already holds would count for something else or for nothing
bool startsTomorrow(Habit now, HabitRule next, DateTime today) {
  if (now.amountOn(today) <= 0) return false;
  final todays = now.ruleOn(today);
  return !next.countsLike(todays) || !next.hasSameSchedule(todays);
}

// brings the changes of a form into the habit as it is stored by now
Habit applyHabitEdit(Habit now, Habit before, Habit after, DateTime today) {
  final merged = _merge(now, before, after);
  final kept = merged.copyWith(
    startDate: _start(now, merged),
    endDate: _end(now, merged),
  );
  return kept.copyWith(previousRules: _rules(now, kept, today.startOfDay));
}

// what the form left alone may have changed on another device meanwhile
Habit _merge(Habit now, Habit before, Habit after) {
  final (old, next) = (before.rule, after.rule);
  final hasGoal = !next.hasSameGoal(old) || !next.hasSameUnit(old);
  final hasSchedule = !next.hasSameSchedule(old);
  final hasLook =
      after.category != before.category ||
      after.color != before.color ||
      after.iconCodePoint != before.iconCodePoint;
  final goal = hasGoal ? after : now;
  final schedule = hasSchedule ? after : now;
  final look = hasLook ? after : now;
  final courses = after.connectedCourseIds;
  final hasCourses =
      courses.length != before.connectedCourseIds.length ||
      !courses.toSet().containsAll(before.connectedCourseIds);
  return now.copyWith(
    name: after.name == before.name ? now.name : after.name,
    category: look.category,
    color: look.color,
    iconCodePoint: look.iconCodePoint,
    iconFamily: look.iconFamily,
    iconPackage: look.iconPackage,
    type: goal.type,
    targetValue: goal.targetValue,
    unit: goal.unit,
    comparator: goal.comparator,
    frequencyType: schedule.frequencyType,
    weekDays: schedule.weekDays,
    intervalDays: schedule.intervalDays,
    frequencyPeriod: schedule.frequencyPeriod,
    frequencyGoal: schedule.frequencyGoal,
    startDate: after.startDate == before.startDate
        ? now.startDate
        : after.startDate,
    endDate: after.endDate == before.endDate ? now.endDate : after.endDate,
    connectedCourseIds: hasCourses ? courses : now.connectedCourseIds,
  );
}

// no logged day may end up outside the dates
DateTime _start(Habit now, Habit next) {
  final first = now.loggedDays.firstOrNull;
  final start = next.startDate;
  if (first == null || !start.isAfter(first)) return start;
  return now.startDate.isAfter(first) ? now.startDate : first;
}

DateTime? _end(Habit now, Habit next) {
  final last = now.loggedDays.lastOrNull;
  final end = next.endDate;
  if (end == null || end == now.endDate) return end;
  if (last != null && end.isBefore(last)) return last;
  return end.isBefore(next.startDate) ? next.startDate : end;
}

List<HabitRule> _rules(Habit now, Habit next, DateTime today) {
  final rule = next.rule;
  var known = now;
  final todays = now.ruleOn(today);
  // another word for the same count belongs to the days before as well
  if (rule.countsLike(todays) && !rule.hasSameUnit(todays)) {
    known = _renamed(now, todays.unit, rule.unit);
  }
  final from = startsTomorrow(now, rule, today) ? today.addDays(1) : today;
  final first = [next.startDate.startOfDay, ...now.loggedDays].reduce(_earlier);
  final past = [
    ..._until(known, from, today, next.endDate),
  ].where((one) => one.until!.isAfter(first));

  final rules = <HabitRule>[];
  for (final one in past) {
    // two in a row that ask the same are one
    if (rules.isNotEmpty && rules.last.isSame(one)) rules.removeLast();
    rules.add(one);
  }
  if (rules.isNotEmpty && rules.last.isSame(rule)) rules.removeLast();
  return rules;
}

DateTime _earlier(DateTime a, DateTime b) => a.isBefore(b) ? a : b;

Habit _renamed(Habit habit, String from, String to) => habit.copyWith(
  unit: habit.rule.unit == from ? to : habit.unit,
  previousRules: [
    for (final past in habit.previousRules)
      past.type == HabitType.numeric && past.unit == from
          ? past.copyWith(unit: to)
          : past,
  ],
);

// the rules before that day, also of the time a habit was over and is not now
Iterable<HabitRule> _until(
  Habit now,
  DateTime from,
  DateTime today,
  DateTime? nextEnd,
) sync* {
  final end = now.endDate?.startOfDay;
  final isReopened =
      end != null &&
      end.isBefore(today.addDays(-1)) &&
      (nextEnd == null || !nextEnd.isBefore(today));
  final last = isReopened ? end.addDays(1) : from;
  yield* now.previousRules.where((past) => past.until!.isBefore(last));
  yield now.ruleOn(last.addDays(-1)).copyWith(until: last);
  if (isReopened) {
    yield HabitRule(
      until: from,
      type: now.rule.type,
      target: now.targetValue,
      unit: now.rule.unit,
      comparator: now.comparator,
      frequency: HabitFrequencyType.specificDays,
      cycleStart: now.rule.cycleStart,
    );
  }
}
