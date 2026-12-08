import 'package:numer_app/app/app_state.dart';

import '../models/habit.dart';
import '../models/habit_progress.dart';

// a habit that met its period goes away, except on the days that count for it
List<Habit> habitsDueOn(
  List<Habit> habits,
  DateTime date,
  WeekStart weekStart,
) => [
  for (final habit in habits)
    if (isHabitDueOn(habit, date, weekStart)) habit,
];

bool isHabitDueOn(Habit habit, DateTime date, WeekStart weekStart) {
  if (!habit.isScheduledFor(date)) return false;
  // a limit holds on every day, also once enough of them were kept
  if (habit.ruleOn(date).isLimit || habit.isDoneOn(date)) return true;
  return !habit.isGoalMetForPeriod(
    habit.last7,
    date,
    mondayFirst: weekStart == WeekStart.monday,
  );
}
