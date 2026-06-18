import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:provider/provider.dart';

import 'data/habit_service.dart';
import 'habit_dates.dart';
import 'models/habit.dart';
import 'screens/add_habit_sheet.dart';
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
    await context.read<HabitService>().toggleCompletion(
      userId: uid,
      habit: habit,
      date: date,
      completed: logged == null,
    );
    return;
  }
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => HabitLoggingSheet(
      habit: habit,
      date: date,
      userId: uid,
      initialValue: logged,
    ),
  );
}

void showAddHabitSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const AddHabitSheet(),
  );
}
