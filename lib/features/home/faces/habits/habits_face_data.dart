import 'package:flutter/foundation.dart';

import 'package:numer_app/features/habits/habits.dart';

const habitsFaceRows = 4;

@immutable
class HabitFaceItem {
  const HabitFaceItem({
    required this.id,
    required this.name,
    required this.amount,
    required this.target,
    this.type = HabitType.yesNo,
    this.comparator = HabitComparator.atLeast,
    this.unit,
    this.streak = 0,
    this.streakPeriod,
  });

  final String id;
  final String name;
  final double amount;
  final double target;

  // amounts of a timed habit are seconds
  final HabitType type;
  final HabitComparator comparator;
  final String? unit;
  final int streak;

  // null counts days
  final HabitPeriod? streakPeriod;

  bool get isDone => isHabitMet(amount, target, comparator);

  bool get isLimit =>
      type != HabitType.yesNo && comparator == HabitComparator.lessThan;

  double get progress {
    if (isLimit && isDone) return 1;
    if (target <= 0) return isLimit ? 0 : 1;
    return (amount / target).clamp(0.0, 1.0).toDouble();
  }

  bool get isPartial => type != HabitType.yesNo && amount > 0 && !isDone;
}

typedef HabitDay = ({int done, int total});

@immutable
class HabitsFaceData {
  const HabitsFaceData({
    required this.shown,
    required this.week,
    required this.hasHabits,
  });

  // at most four of the habits due today
  final List<HabitFaceItem> shown;

  // seven days, today last
  final List<HabitDay> week;
  final bool hasHabits;

  int get done => week.last.done;

  int get total => week.last.total;

  bool get isAllDone => total > 0 && done == total;

  double get progress => total == 0 ? 0 : done / total;

  int get fullDays => week.where(isFull).length;

  static bool isFull(HabitDay day) => day.total > 0 && day.done == day.total;
}

// keeps the rows still while they are checked off, and brings the open ones first
List<HabitFaceItem> pickHabits(
  List<HabitFaceItem> due,
  Set<String> shownBefore,
) {
  if (due.length <= habitsFaceRows) return due;
  final kept = [
    for (final item in due)
      if (shownBefore.contains(item.id)) item,
  ];
  final open = due.where((item) => !item.isDone);
  final isUsedUp = open.isNotEmpty && kept.every((item) => item.isDone);
  final picked = <String>{
    if (!isUsedUp) ...kept.map((item) => item.id),
    ...open.map((item) => item.id),
    ...due.map((item) => item.id),
  }.take(habitsFaceRows).toSet();
  return [
    for (final item in due)
      if (picked.contains(item.id)) item,
  ];
}
