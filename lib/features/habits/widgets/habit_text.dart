import 'package:intl/intl.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';

import '../models/habit.dart';
import '../models/habit_progress.dart';

String habitNumber(AppLocalizations l10n, double value) =>
    NumberFormat.decimalPattern(l10n.localeName).format(value);

// a goal may hold seconds, which the shared format leaves out
String habitDuration(AppLocalizations l10n, double amount) {
  final total = amount.round();
  final seconds = total % 60;
  if (seconds == 0) return formatDuration(l10n, total);
  final rest = l10n.habitSeconds(seconds);
  return total < 60 ? rest : '${formatDuration(l10n, total - seconds)} $rest';
}

String habitTarget(AppLocalizations l10n, Habit habit) =>
    _habitTarget(l10n, habit.type, habit.targetValue, habit.unit);

String _habitTarget(
  AppLocalizations l10n,
  HabitType type,
  double target,
  String? unit,
) {
  if (type == HabitType.time) return habitDuration(l10n, target);
  return '${habitNumber(l10n, target)} ${unit?.trim() ?? ''}'.trim();
}

String habitAmount(AppLocalizations l10n, Habit habit, double amount) =>
    habitAmountFor(
      l10n,
      type: habit.type,
      comparator: habit.comparator,
      amount: amount,
      target: habit.targetValue,
      unit: habit.unit,
    );

String habitAmountFor(
  AppLocalizations l10n, {
  required HabitType type,
  required HabitComparator comparator,
  required double amount,
  required double target,
  String? unit,
}) {
  final targetText = _habitTarget(l10n, type, target, unit);
  if (_habitLimit(l10n, type, comparator, targetText) case final limit?) {
    if (amount <= 0) return upperFirst(limit);
    final done = type == HabitType.time
        ? habitDuration(l10n, amount)
        : habitNumber(l10n, amount);
    return '$done, $limit';
  }
  return switch (type) {
    HabitType.yesNo =>
      amount > 0 ? l10n.habitStateDone : l10n.habitRequirementMarkDone,
    HabitType.numeric => l10n.habitAmountOf(
      habitNumber(l10n, amount),
      targetText,
    ),
    HabitType.time =>
      amount > 0 && amount != target
          ? l10n.habitAmountOf(habitDuration(l10n, amount), targetText)
          : targetText,
  };
}

// what a tap on the ring does
String habitRingLabel(
  AppLocalizations l10n,
  Habit habit, {
  required bool isDone,
}) => habitTapTakesBack(habit, isDone: isDone)
    ? l10n.habitUnmarkNamed(habit.name)
    : habit.type == HabitType.yesNo
    ? l10n.habitMarkNamed(habit.name)
    : l10n.habitLogNamed(habit.name);

// at least is what a target means anyway, the other two are said
String? habitLimit(AppLocalizations l10n, Habit habit) =>
    _habitLimit(l10n, habit.type, habit.comparator, habitTarget(l10n, habit));

String? _habitLimit(
  AppLocalizations l10n,
  HabitType type,
  HabitComparator comparator,
  String target,
) {
  if (type == HabitType.yesNo) return null;
  final word = switch (comparator) {
    HabitComparator.lessThan => l10n.habitComparatorLessThan,
    HabitComparator.exactly => l10n.habitComparatorExactly,
    _ => null,
  };
  return word == null ? null : '${lowerFirst(word)} $target';
}

String lowerFirst(String text) =>
    text.isEmpty ? text : text[0].toLowerCase() + text.substring(1);

String upperFirst(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

String habitRule(AppLocalizations l10n, Habit habit) {
  final goal = habit.frequencyGoal ?? 1;
  return switch (habit.frequencyType) {
    HabitFrequencyType.daily => l10n.habitFrequencyEveryDay,
    HabitFrequencyType.interval => l10n.habitCycle(
      habit.intervalDays,
      habit.frequencyGoal ?? 0,
    ),
    HabitFrequencyType.repeatsInPeriod => switch (habit.frequencyPeriod) {
      HabitPeriod.month => l10n.habitTimesAMonth(goal),
      HabitPeriod.year => l10n.habitTimesAYear(goal),
      _ => l10n.habitTimesAWeek(goal),
    },
    HabitFrequencyType.specificDays => _days(l10n, habit),
  };
}

const _listed = 3;

String _days(AppLocalizations l10n, Habit habit) {
  final days = habit.weekDays.toList()..sort();
  if (days.isEmpty) return l10n.habitNoDays;
  switch (habit.frequencyPeriod) {
    case HabitPeriod.month:
      return days.length > _listed
          ? l10n.habitMonthDayCount(days.length)
          : l10n.habitMonthDays(days.length, days.join(', '));
    case HabitPeriod.year:
      return days.length > _listed
          ? l10n.habitYearDayCount(days.length)
          : days.map((code) => habitYearDate(l10n, code)).join(', ');
    default:
      if (days.length == DateTime.daysPerWeek) {
        return l10n.habitFrequencyEveryDay;
      }
      final format = DateFormat.E(l10n.localeName);
      // the fifth of january 2026 is a monday
      return days
          .map((day) => format.format(DateTime(2026, 1, 4 + day)))
          .join(', ');
  }
}

// a date of any year is kept as the month times a hundred plus the day
String habitYearDate(AppLocalizations l10n, int code) =>
    DateFormat('d MMM', l10n.localeName)
    // a leap year, so the twenty ninth of february stays itself
    .format(DateTime(2024, code ~/ 100, code % 100));

String habitDate(AppLocalizations l10n, DateTime day) =>
    DateFormat('d MMM y', l10n.localeName).format(day);

String habitDayName(AppLocalizations l10n, DateTime day) =>
    DateFormat('EEEE d MMMM', l10n.localeName).format(day);

String habitShortDay(AppLocalizations l10n, DateTime day) =>
    DateFormat('EEE d MMM', l10n.localeName).format(day);

// a day with its name and what came of it, for a screen reader
String habitDayLabel(
  AppLocalizations l10n,
  Habit habit,
  DateTime day, {
  required DateTime today,
}) {
  final then = habit.asOf(day);
  final state = habit.isDoneOn(day, today: today)
      ? l10n.habitStateDone
      : !habit.isScheduledFor(day)
      ? l10n.habitStateRest
      : then.type == HabitType.yesNo
      ? l10n.habitStateNotDone
      : habitAmount(l10n, then, habit.amountOn(day));
  return '${habitDayName(l10n, day)}, $state';
}
