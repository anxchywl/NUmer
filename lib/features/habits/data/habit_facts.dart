import '../models/habit.dart';
import '../models/habit_progress.dart';

Set<String> habitDoneKeys(Habit habit) => {
  for (final key in habit.last7.keys)
    if (DateTime.tryParse(key) case final day? when habit.isDoneOn(day)) key,
};
