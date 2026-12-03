import 'package:numer_app/core/data/calendar_days.dart';

import '../habit_dates.dart';
import '../models/habit.dart';
import '../models/habit_progress.dart';

// days with something logged that met what was asked
Set<String> habitDoneKeys(Habit habit) => {
  for (final key in habit.last7.keys)
    if (DateTime.tryParse(key) case final day?
        when habit.ruleOn(day).isMet(habit.amountOn(day)))
      key,
};

// every day a run counts, today with nothing keeps a limit until it is passed
Set<String> habitKeptKeys(Habit habit, DateTime today) => {
  ...habitDoneKeys(habit),
  ...habitFreeKeys(habit, today),
};

Iterable<String> habitFreeKeys(Habit habit, DateTime today) sync* {
  final rules = [habit.rule, ...habit.previousRules];
  if (!rules.any((rule) => rule.isLimit)) return;
  final last = today.startOfDay;
  var day = habit.startDate.startOfDay;
  for (; !day.isAfter(last); day = day.addDays(1)) {
    if (habit.isFreeOn(day)) yield dateKey(day);
  }
}
