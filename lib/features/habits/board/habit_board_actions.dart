import 'package:flutter/material.dart';

import '../models/habit.dart';

// what a row can ask of the page
class HabitBoardActions {
  const HabitBoardActions({
    required this.open,
    required this.edit,
    required this.toggle,
    required this.finish,
    required this.takeBack,
    required this.takenBack,
    required this.archive,
    required this.restore,
    required this.remove,
  });

  final ValueChanged<Habit> open;
  final ValueChanged<Habit> edit;
  final ValueChanged<Habit> toggle;
  final ValueChanged<Habit> finish;
  final ValueChanged<Habit> takeBack;

  // the amount a swipe back would leave
  final double Function(Habit habit) takenBack;
  final ValueChanged<Habit> archive;
  final ValueChanged<Habit> restore;
  final ValueChanged<Habit> remove;
}
