import 'package:numer_app/core/data/calendar_days.dart';

import '../habit_dates.dart';
import 'habit.dart';

const maxHabitTarget = 10000.0;
const maxHabitSeconds = 86399.0;
const habitTimeStep = 300.0;
const _tolerance = 0.001;

// zero is never done, a limit without anything is judged by its day
bool isHabitMet(double amount, double target, HabitComparator comparator) {
  if (amount <= 0) return false;
  return switch (comparator) {
    HabitComparator.lessThan => amount <= target + _tolerance,
    HabitComparator.exactly => (amount - target).abs() < _tolerance,
    HabitComparator.atLeast ||
    HabitComparator.any => amount >= target - _tolerance,
  };
}

// there is nothing between done and not done
bool habitTapTakesBack(Habit habit, {required bool isDone}) =>
    isDone &&
    (habit.type == HabitType.yesNo ||
        habit.comparator == HabitComparator.exactly);

extension HabitProgress on Habit {
  double amountOn(DateTime day) => last7[dateKey(day)] ?? 0;

  // by the current rule, a day of an edited habit is asked through asOf
  bool isMet(double amount) => isHabitMet(amount, targetValue, comparator);

  // an empty day keeps a limit once it is over
  bool isDoneOn(DateTime day, {DateTime? today}) =>
      ruleOn(day).isMet(amountOn(day)) ||
      day.isBefore((today ?? DateTime.now()).startOfDay) && isFreeOn(day);

  // a limit was asked and nothing was logged
  bool isFreeOn(DateTime day) =>
      ruleOn(day).isLimit && amountOn(day) <= 0 && isScheduledFor(day);

  double get step => type == HabitType.time ? habitTimeStep : 1;

  // the most a day can hold
  double get most => type == HabitType.time ? maxHabitSeconds : maxHabitTarget;

  double shareOf(double amount) =>
      targetValue <= 0 ? 0 : (amount / targetValue).clamp(0.0, 1.0).toDouble();

  // every day that holds something, from the first
  List<DateTime> get loggedDays => [
    for (final MapEntry(:key, :value) in last7.entries)
      if (value > 0) ?DateTime.tryParse(key),
  ]..sort();
}
