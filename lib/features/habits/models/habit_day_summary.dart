import 'package:numer_app/app/app_state.dart';

import '../widgets/habits_due_on.dart';
import 'habit.dart';
import 'habit_progress.dart';

({int done, int total}) summarizeHabitsForDay(
  List<Habit> habits,
  DateTime day, {
  required bool mondayFirst,
}) {
  final due = habitsDueOn(
    habits,
    day,
    mondayFirst ? WeekStart.monday : WeekStart.sunday,
  );
  final done = due.where((habit) => habit.isDoneOn(day)).length;
  return (done: done, total: due.length);
}
