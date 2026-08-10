import '../habit_dates.dart';
import 'habit.dart';

const _tolerance = 0.001;

// zero is never done, also for a habit that wants less than its target
bool isHabitMet(double amount, double target, HabitComparator comparator) {
  if (amount <= 0) return false;
  return switch (comparator) {
    HabitComparator.lessThan => amount <= target + _tolerance,
    HabitComparator.exactly => (amount - target).abs() < _tolerance,
    HabitComparator.atLeast ||
    HabitComparator.any => amount >= target - _tolerance,
  };
}

extension HabitProgress on Habit {
  double amountOn(DateTime day) => last7[dateKey(day)] ?? 0;

  bool isMet(double amount) => isHabitMet(amount, targetValue, comparator);

  bool isDoneOn(DateTime day) => isMet(amountOn(day));

  double shareOf(double amount) =>
      targetValue <= 0 ? 0 : (amount / targetValue).clamp(0.0, 1.0).toDouble();

  double shareOn(DateTime day) => shareOf(amountOn(day));
}
