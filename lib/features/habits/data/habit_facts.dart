import '../models/habit.dart';
import '../models/habit_progress.dart';

Set<String> habitDoneKeys(Habit habit) => {
  for (final MapEntry(:key, :value) in habit.last7.entries)
    if (habit.isMet(value)) key,
};
