import 'package:flutter/material.dart';
import '../models/habit.dart';
import 'habits_clearances.dart';
import 'habits_empty_sliver.dart';
import 'today_habit_item.dart';

class TodayHabitsSliver extends StatelessWidget {
  const TodayHabitsSliver({
    super.key,
    required this.habits,
    required this.selectedDate,
    required this.onToggle,
    required this.onCreate,
  });

  final List<Habit> habits;
  final DateTime selectedDate;
  final void Function(Habit habit) onToggle;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.only(bottom: progressBottomClearance(context)),
      sliver: habits.isEmpty
          ? HabitsEmptySliver.nothingDue(
              dueDate: selectedDate,
              onCreate: onCreate,
            )
          : SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final habit = habits[index];
                return TodayHabitItem(
                  habit: habit,
                  selectedDate: selectedDate,
                  onToggle: () => onToggle(habit),
                );
              }, childCount: habits.length),
            ),
    );
  }
}
