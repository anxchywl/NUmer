import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';

import 'create/habit_sheet_frame.dart';
import 'data/habit_service.dart';
import 'habit_dates.dart';
import 'habit_editing.dart';
import 'models/habit.dart';
import 'screens/add_habit_sheet.dart';
import 'screens/edit_habit_sheet.dart';
import 'screens/habit_calendar_sheet.dart';
import 'screens/habit_details_sheet.dart';
import 'widgets/habit_logging_sheet.dart';

// a yes or no habit flips at once, any other opens its logging sheet
Future<void> toggleHabit(
  BuildContext context,
  Habit habit,
  DateTime date,
) async {
  if (isFutureDate(date)) return;
  HapticFeedback.lightImpact();
  final uid = context.read<AuthController>().currentUser?.uid;
  if (uid == null) return;

  final logged = habit.last7[dateKey(date)];
  if (habit.type == HabitType.yesNo) {
    return logHabit(context, habit, date, logged == null ? 1 : 0);
  }
  await showHabitSheet<void>(
    context,
    HabitLoggingSheet(
      habit: habit,
      date: date,
      userId: uid,
      initialValue: logged,
    ),
  );
}

// writes the whole amount of a day, zero takes the day back
Future<void> logHabit(
  BuildContext context,
  Habit habit,
  DateTime date,
  double amount,
) async {
  final uid = context.read<AuthController>().currentUser?.uid;
  if (uid == null || isFutureDate(date)) return;
  await context.read<HabitService>().toggleCompletion(
    userId: uid,
    habit: habit,
    date: date,
    completed: amount > 0,
    value: amount,
    mondayFirst: context.read<AppState>().weekStart == WeekStart.monday,
  );
}

Future<void> showAddHabitSheet(BuildContext context) async {
  final weekStart = context.read<AppState>().weekStart;
  final created = await showHabitSheet<Habit>(context, const AddHabitSheet());
  if (created == null || !context.mounted) return;
  HabitEditing.of(context)?.tellAdded(created, weekStart);
}

Future<void> showEditHabitSheet(BuildContext context, Habit habit) =>
    showHabitSheet<void>(context, EditHabitSheet(habit: habit));

Future<void> showHabitDetails(
  BuildContext context,
  Habit habit,
  DateTime day,
) => showHabitSheet<void>(context, HabitDetailsSheet(habit: habit, day: day));

Future<void> showHabitCalendar(BuildContext context) =>
    showHabitSheet<void>(context, const HabitCalendarSheet());
