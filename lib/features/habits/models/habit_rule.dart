import 'dart:math';

import 'package:numer_app/core/data/calendar_days.dart';

import '../habit_dates.dart';
import 'habit.dart';
import 'habit_progress.dart';

// what a habit asks of a day, an edited habit keeps the rules its earlier days had
class HabitRule {
  const HabitRule({
    this.until,
    required this.type,
    required this.target,
    this.unit = '',
    this.comparator = HabitComparator.atLeast,
    this.frequency = HabitFrequencyType.daily,
    this.days = const {},
    this.work = 0,
    this.goal,
    this.period = HabitPeriod.week,
    required this.cycleStart,
  });

  // the first day it no longer holds for, the current rule has none
  final DateTime? until;
  final HabitType type;
  final double target;
  final String unit;
  final HabitComparator comparator;
  final HabitFrequencyType frequency;
  final Set<int> days;
  final int work;
  final int? goal;
  final HabitPeriod period;
  final DateTime cycleStart;

  bool get isByPeriod =>
      frequency == HabitFrequencyType.repeatsInPeriod && (goal ?? 0) > 0;

  bool get isLimit =>
      type != HabitType.yesNo && comparator == HabitComparator.lessThan;

  // a month asks for no more days than it has
  int? goalOn(DateTime day) {
    final goal = this.goal;
    if (goal == null || period != HabitPeriod.month) return goal;
    return min(goal, DateTime(day.year, day.month + 1, 0).day);
  }

  bool isMet(double amount) => isHabitMet(amount, target, comparator);

  bool asks(DateTime day) => switch (frequency) {
    // a number of times per period shows on every day of it
    HabitFrequencyType.daily || HabitFrequencyType.repeatsInPeriod => true,
    HabitFrequencyType.specificDays => days.contains(switch (period) {
      HabitPeriod.week => day.weekday,
      HabitPeriod.month => day.day,
      HabitPeriod.year => day.month * 100 + day.day,
    }),
    HabitFrequencyType.interval => _isWork(day),
  };

  // the days of work come first in a cycle
  bool _isWork(DateTime day) {
    final cycle = work + (goal ?? 0);
    return cycle == 0 || day.calendarDaysSince(cycleStart) % cycle < work;
  }

  bool hasSameGoal(HabitRule other) {
    if (type != other.type) return false;
    if (type == HabitType.yesNo) return true;
    HabitComparator plain(HabitComparator one) =>
        one == HabitComparator.any ? HabitComparator.atLeast : one;
    return (target - other.target).abs() < 0.001 &&
        plain(comparator) == plain(other.comparator);
  }

  bool hasSameUnit(HabitRule other) =>
      type != HabitType.numeric || unit.trim() == other.unit.trim();

  bool hasSameSchedule(HabitRule other) {
    if (frequency != other.frequency) return false;
    return switch (frequency) {
      HabitFrequencyType.daily => true,
      HabitFrequencyType.specificDays =>
        period == other.period &&
            days.length == other.days.length &&
            days.containsAll(other.days),
      HabitFrequencyType.repeatsInPeriod =>
        period == other.period && (goal ?? 1) == (other.goal ?? 1),
      HabitFrequencyType.interval =>
        work == other.work &&
            (goal ?? 0) == (other.goal ?? 0) &&
            cycleStart == other.cycleStart,
    };
  }

  bool isSame(HabitRule other) =>
      hasSameGoal(other) && hasSameUnit(other) && hasSameSchedule(other);

  // an amount logged under one means something else under the other
  bool countsLike(HabitRule other) =>
      type == other.type && (hasSameUnit(other) || hasSameGoal(other));

  HabitRule copyWith({DateTime? until, String? unit}) => HabitRule(
    until: until ?? this.until,
    type: type,
    target: target,
    unit: unit ?? this.unit,
    comparator: comparator,
    frequency: frequency,
    days: days,
    work: work,
    goal: goal,
    period: period,
    cycleStart: cycleStart,
  );

  Map<String, dynamic> toJson() => {
    'until': dateKey(until!),
    't': type.index,
    'tv': target,
    'u': unit,
    'co': comparator.index,
    'fq': frequency.index,
    'wd': days.toList(),
    'iv': work,
    'fg': goal,
    'fp': period.index,
    'cs': dateKey(cycleStart),
  };

  // null for an entry this version cannot read
  static HabitRule? tryParse(Object? json) {
    if (json is! Map) return null;
    DateTime? day(Object? key) => key is String ? DateTime.tryParse(key) : null;
    T? at<T>(List<T> values, Object? index) =>
        index is num && index >= 0 && index < values.length
        ? values[index.toInt()]
        : null;
    final until = day(json['until']);
    final type = at(HabitType.values, json['t']);
    final frequency = at(HabitFrequencyType.values, json['fq']);
    final target = json['tv'];
    if (until == null || type == null || frequency == null || target is! num) {
      return null;
    }
    final (unit, days, work, goal) = (
      json['u'],
      json['wd'],
      json['iv'],
      json['fg'],
    );
    return HabitRule(
      until: until,
      type: type,
      target: target.toDouble(),
      unit: unit is String ? unit : '',
      comparator:
          at(HabitComparator.values, json['co']) ?? HabitComparator.atLeast,
      frequency: frequency,
      days: days is List
          ? {for (final one in days.whereType<num>()) one.toInt()}
          : const {},
      work: work is num ? work.toInt() : 0,
      goal: goal is num ? goal.toInt() : null,
      period: at(HabitPeriod.values, json['fp']) ?? HabitPeriod.week,
      cycleStart: day(json['cs']) ?? until,
    );
  }
}
