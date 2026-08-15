import 'package:flutter/material.dart';

import 'package:numer_app/core/data/calendar_days.dart';

import '../models/habit.dart';
import '../models/habit_category.dart';
import '../models/habit_progress.dart';
import 'habit_category_choices.dart';

const maxHabitTarget = 10000.0;
const maxHabitSeconds = 86399.0;
const _maxCycle = 365;
const _firstTime = 1800.0;

// the answers given so far, while a habit is created or edited
class HabitForm extends ChangeNotifier {
  HabitForm({HabitCategory? category, DateTime? today})
    : _old = null,
      category = category ?? habitCategoryChoices.first,
      startDate = (today ?? DateTime.now()).startOfDay {
    _listen();
  }

  HabitForm.of(Habit habit)
    : _old = habit,
      category = null,
      type = habit.type,
      comparator = habit.comparator == HabitComparator.any
          ? HabitComparator.atLeast
          : habit.comparator,
      startDate = habit.startDate,
      endDate = habit.endDate,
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

  final Habit? _old;
  final name = TextEditingController();
  final target = TextEditingController();
  final unit = TextEditingController();
  final goal = TextEditingController();
  final work = TextEditingController();
  final rest = TextEditingController();

  // null while editing, a habit keeps the look it was made with
  HabitCategory? category;
  HabitType type = HabitType.yesNo;
  HabitComparator comparator = HabitComparator.atLeast;
  double seconds = _firstTime;
  Set<String> courses = {};
  bool showsMore = false;

  // a goal once made with seconds keeps them
  bool hasSeconds = false;
  HabitFrequencyType frequency = HabitFrequencyType.daily;
  HabitPeriod period = HabitPeriod.week;
  Set<int> days = {};
  DateTime startDate;
  DateTime? endDate;

  List<TextEditingController> get _fields => [
    name,
    target,
    unit,
    goal,
    work,
    rest,
  ];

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
      clampGoal();
    });
  }

  int get _maxGoal => switch (period) {
    HabitPeriod.week => 7,
    HabitPeriod.month => 31,
    HabitPeriod.year => 365,
  };

  void clampGoal() => _clamp(goal, _maxGoal);
  void clampCycle() {
    _clamp(work, _maxCycle);
    _clamp(rest, _maxCycle);
  }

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

  double get _target => switch (type) {
    HabitType.yesNo => 1,
    HabitType.numeric => double.tryParse(target.text) ?? 0,
    HabitType.time => seconds,
  };

  static int _number(TextEditingController field) =>
      int.tryParse(field.text) ?? 0;

  bool get hasName => name.text.trim().isNotEmpty;
  bool get hasGoal => _target > 0;
  bool get hasSchedule => switch (frequency) {
    HabitFrequencyType.daily => true,
    HabitFrequencyType.specificDays => days.isNotEmpty,
    HabitFrequencyType.repeatsInPeriod => _number(goal) > 0,
    HabitFrequencyType.interval => _number(work) > 0 && _number(rest) > 0,
  };

  Set<String> get _courses => type == HabitType.numeric ? {} : courses;

  Habit create() {
    final look = category!;
    final isCycle = frequency == HabitFrequencyType.interval;
    return Habit(
      id: '',
      name: name.text.trim(),
      color: look.color,
      iconCodePoint: look.iconCodePoint,
      iconFamily: 'MaterialIcons',
      category: look.name,
      type: type,
      targetValue: _target,
      unit: type == HabitType.numeric ? unit.text.trim() : '',
      comparator: type == HabitType.yesNo
          ? HabitComparator.atLeast
          : comparator,
      frequencyType: frequency,
      weekDays: frequency == HabitFrequencyType.specificDays ? {...days} : {},
      intervalDays: isCycle ? _number(work) : 0,
      frequencyPeriod: period,
      // a cycle keeps its days off here
      frequencyGoal: switch (frequency) {
        HabitFrequencyType.interval => _number(rest),
        HabitFrequencyType.repeatsInPeriod => _number(goal),
        _ => null,
      },
      startDate: startDate,
      endDate: endDate,
      createdAt: DateTime.now(),
      connectedCourseIds: _courses.toList(),
    );
  }

  // only what the edit sheet offers, the rest stays as it was stored
  Habit edited() {
    final old = _old!;
    final hasTarget = type != HabitType.yesNo;
    return old.copyWith(
      name: name.text.trim(),
      targetValue: hasTarget ? _target : old.targetValue,
      comparator: hasTarget && comparator != _shown(old)
          ? comparator
          : old.comparator,
      unit: type == HabitType.numeric ? unit.text.trim() : old.unit,
      connectedCourseIds: _courses.toList(),
    );
  }

  static HabitComparator _shown(Habit habit) =>
      habit.comparator == HabitComparator.any
      ? HabitComparator.atLeast
      : habit.comparator;

  bool get isChanged {
    final old = _old;
    if (old == null) return true;
    final next = edited();
    final before = old.connectedCourseIds.toSet();
    return next.name != old.name ||
        !_isSame(next.targetValue, old.targetValue) ||
        next.comparator != old.comparator ||
        (next.unit ?? '') != (old.unit ?? '') ||
        !(before.length == _courses.length && before.containsAll(_courses));
  }

  static bool _isSame(double a, double b) =>
      isHabitMet(a, b, HabitComparator.exactly) || a == b;

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }
}
