import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';

import 'create/habit_sheet_frame.dart';
import 'data/habit_service.dart';
import 'habit_dates.dart';
import 'habit_editing.dart';
import 'models/habit.dart';
import 'models/habit_progress.dart';
import 'screens/add_habit_sheet.dart';
import 'screens/edit_habit_sheet.dart';
import 'screens/habit_calendar_sheet.dart';
import 'screens/habit_details_sheet.dart';
import 'widgets/habit_logging_sheet.dart';

// a yes or no habit flips at once, a met exact goal is taken back, any other opens its sheet
Future<void> toggleHabit(
  BuildContext context,
  Habit habit,
  DateTime date,
) async {
  if (isFutureDate(date)) return;
  final uid = context.read<AuthController>().currentUser?.uid;
  if (uid == null) return;

  final logged = habit.last7[dateKey(date)];
  final then = habit.asOf(date);
  final isTakenBack = then.type == HabitType.yesNo
      ? logged != null
      : habitTapTakesBack(then, isDone: then.isMet(logged ?? 0));
  if (then.type == HabitType.yesNo || isTakenBack) {
    NumerFeedback.play(isTakenBack ? NumerTouch.off : NumerTouch.done);
    return logHabit(context, habit, date, isTakenBack ? 0 : 1);
  }
  await showHabitSheet<void>(
    context,
    HabitLoggingSheet(
      habit: then,
      date: date,
      userId: uid,
      initialValue: logged,
    ),
  );
}

// an empty day becomes done at once, an amount already there is never lost to a tap and a
// limit is never filled by one
Future<void> markHabitDay(
  BuildContext context,
  Habit habit,
  DateTime day,
) async {
  final then = habit.asOf(day);
  final target = then.targetValue;
  if (then.type == HabitType.yesNo ||
      then.rule.isLimit ||
      then.amountOn(day) > 0 ||
      target <= 0) {
    return toggleHabit(context, habit, day);
  }
  NumerFeedback.play(NumerTouch.done);
  await logHabit(context, habit, day, target);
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
