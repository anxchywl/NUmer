import 'dart:math';

import 'package:flutter/material.dart';

import 'package:numer_app/core/data/calendar_days.dart';

import '../data/habit_edit.dart';
import '../models/habit.dart';
import '../models/habit_category.dart';
import '../models/habit_progress.dart';
import 'habit_category_choices.dart';

const maxHabitTarget = 10000.0;
const maxHabitSeconds = 86399.0;
const _firstTime = 1800.0;

// the answers given so far, while a habit is created or edited
class HabitForm extends ChangeNotifier {
  HabitForm({HabitCategory? category, DateTime? today})
    : old = null,
      category = category ?? habitCategoryChoices.first,
      today = (today ?? DateTime.now()).startOfDay,
      startDate = (today ?? DateTime.now()).startOfDay {
    _listen();
  }

  HabitForm.of(Habit habit, {DateTime? today})
    : old = habit,
      category = null,
      today = (today ?? DateTime.now()).startOfDay,
      type = habit.type,
      comparator = habit.comparator == HabitComparator.any
          ? HabitComparator.atLeast
          : habit.comparator,
      frequency = habit.frequencyType,
      period = habit.rule.period,
      days = habit.frequencyType == HabitFrequencyType.specificDays
          ? {...habit.weekDays}
          : {},
      goal = habit.frequencyType == HabitFrequencyType.repeatsInPeriod
          ? habit.frequencyGoal ?? 1
          : _firstGoal,
      startDate = habit.startDate.startOfDay,
      endDate = habit.endDate?.startOfDay,
      courses = {...habit.connectedCourseIds} {
    name.text = habit.name;
    unit.text = habit.unit ?? '';
    if (type == HabitType.numeric) target.text = _written(habit.targetValue);
    if (type == HabitType.time) {
      seconds = habit.targetValue;
      hasSeconds = seconds % 60 != 0;
    }
    _listen();
  }

  static const _firstGoal = 3;

  // the habit as it was when the form opened, none while one is created
  final Habit? old;
  final DateTime today;
  final name = TextEditingController();
  final target = TextEditingController();
  final unit = TextEditingController();

  // null while an edited habit keeps the look it has
  HabitCategory? category;
  HabitType type = HabitType.yesNo;
  HabitComparator comparator = HabitComparator.atLeast;
  double seconds = _firstTime;
  Set<String> courses = {};

  // a goal once made with seconds keeps them
  bool hasSeconds = false;
  HabitFrequencyType frequency = HabitFrequencyType.daily;
  HabitPeriod period = HabitPeriod.week;
  Set<int> days = {};

  // days within the period
  int goal = _firstGoal;
  DateTime startDate;
  DateTime? endDate;

  List<TextEditingController> get _fields => [name, target, unit];

  void _listen() {
    for (final field in _fields) {
      field.addListener(notifyListeners);
    }
  }

  static String _written(double value) =>
      value == value.roundToDouble() ? '${value.round()}' : '$value';

  void change(VoidCallback edit) {
    edit();
    notifyListeners();
  }

  void toggle<T>(Set<T> set, T item) =>
      change(() => set.contains(item) ? set.remove(item) : set.add(item));

  // days of a week, a month and a year are numbered differently
  void setPeriod(HabitPeriod next) {
    if (next == period) return;
    change(() {
      period = next;
      days = {};
      goal = min(goal, maxGoal);
    });
  }

  int get maxGoal => switch (period) {
    HabitPeriod.week => 7,
    HabitPeriod.month => 31,
    HabitPeriod.year => 365,
  };

  void stepGoal(int by) => change(() => goal = (goal + by).clamp(1, maxGoal));

  void clampTarget() => _clamp(target, maxHabitTarget.round());

  static void _clamp(TextEditingController field, int most) {
    final number = int.tryParse(field.text);
    if (number == null || number <= most) return;
    field.value = TextEditingValue(
      text: '$most',
      selection: TextSelection.collapsed(offset: '$most'.length),
    );
  }

  void setStart(DateTime day) => change(() {
    startDate = day;
    if (endDate?.isBefore(day) ?? false) endDate = null;
  });

  // a day that holds something stays between the two dates
  late final _logged = old?.loggedDays ?? const <DateTime>[];

  DateTime get firstStart => _earlier(DateTime(2025), old?.startDate);

  DateTime get lastStart {
    final first = _logged.firstOrNull;
    final latest = DateTime(today.year + 5, 12, 31);
    if (first == null || first.isAfter(latest)) return latest;
    return _later(first, old?.startDate);
  }

  DateTime get firstEnd => _later(startDate, _logged.lastOrNull);
  DateTime get lastEnd => _later(DateTime(today.year + 6, 12, 31), endDate);

  // where the calendar of the end date opens
  DateTime get nextEnd =>
      _later(firstEnd, endDate ?? _later(startDate, today).addDays(30));

  static DateTime _later(DateTime a, DateTime? b) =>
      b != null && b.isAfter(a) ? b.startOfDay : a;

  static DateTime _earlier(DateTime a, DateTime? b) =>
      b != null && b.isBefore(a) ? b.startOfDay : a;

  double get _target => switch (type) {
    HabitType.yesNo => 1,
    HabitType.numeric => double.tryParse(target.text) ?? 0,
    HabitType.time => seconds,
  };

  bool get hasName => name.text.trim().isNotEmpty;
  bool get hasGoal => _target > 0;
  bool get hasSchedule =>
      frequency != HabitFrequencyType.specificDays || days.isNotEmpty;

  Set<String> get _courses => type == HabitType.numeric ? {} : courses;

  Habit create() => _onto(
    Habit(
      id: '',
      name: '',
      color: category!.color,
      iconCodePoint: category!.iconCodePoint,
      category: category!.name,
      type: type,
      targetValue: _target,
      comparator: comparator,
      frequencyType: frequency,
      startDate: startDate,
      createdAt: DateTime.now(),
    ),
  );

  Habit _onto(Habit habit) {
    final isRepeated = frequency == HabitFrequencyType.repeatsInPeriod;
    return habit.copyWith(
      name: name.text.trim(),
      color: category?.color,
      iconCodePoint: category?.iconCodePoint,
      iconFamily: category == null ? habit.iconFamily : 'MaterialIcons',
      iconPackage: category == null ? habit.iconPackage : null,
      category: category?.name,
      type: type,
      targetValue: _target,
      unit: type == HabitType.numeric ? unit.text.trim() : '',
      comparator: type == HabitType.yesNo
          ? HabitComparator.atLeast
          : comparator,
      frequencyType: frequency,
      weekDays: frequency == HabitFrequencyType.specificDays ? {...days} : {},
      intervalDays: 0,
      frequencyPeriod: period,
      frequencyGoal: isRepeated ? goal : null,
      startDate: startDate,
      endDate: endDate,
      connectedCourseIds: _courses.toList(),
    );
  }

  // what was not changed stays as it was stored
  Habit edited() {
    final old = this.old!;
    // a cycle of work and rest is kept until another frequency is chosen
    final isCycle = frequency == HabitFrequencyType.interval;
    var next = _onto(old);
    if (isCycle || next.rule.hasSameSchedule(old.rule)) {
      next = next.copyWith(
        frequencyType: old.frequencyType,
        weekDays: old.weekDays,
        intervalDays: old.intervalDays,
        frequencyPeriod: old.frequencyPeriod,
        frequencyGoal: old.frequencyGoal,
      );
    }
    if (next.rule.hasSameGoal(old.rule)) {
      next = next.copyWith(
        targetValue: old.targetValue,
        comparator: old.comparator,
        unit: next.rule.hasSameUnit(old.rule) ? old.unit : next.unit,
      );
    }
    final end = old.endDate;
    return next.copyWith(
      startDate: startDate == old.startDate.startOfDay
          ? old.startDate
          : startDate,
      endDate: endDate == end?.startOfDay ? end : endDate,
    );
  }

  bool get isChanged {
    final old = this.old;
    if (old == null) return true;
    final next = edited();
    final before = old.connectedCourseIds.toSet();
    return next.name != old.name ||
        next.category != old.category ||
        next.color != old.color ||
        next.iconCodePoint != old.iconCodePoint ||
        !next.rule.isSame(old.rule) ||
        next.startDate != old.startDate ||
        next.endDate != old.endDate ||
        !(before.length == _courses.length && before.containsAll(_courses));
  }

  // today is logged already and stays as it is
  bool get isFromTomorrow {
    final old = this.old;
    return old != null && startsTomorrow(old, edited().rule, today);
  }

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }
}
