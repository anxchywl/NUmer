import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import '../home/home_fakes.dart';

Habit make(
  String name, {
  HabitType type = HabitType.yesNo,
  double target = 1,
  String unit = '',
  Map<String, double> days = const {},
  HabitComparator comparator = HabitComparator.atLeast,
  HabitFrequencyType frequency = HabitFrequencyType.daily,
  Set<int> weekDays = const {},
  int work = 0,
  int? goal,
  HabitPeriod period = HabitPeriod.week,
  bool archived = false,
  DateTime? start,
  DateTime? end,
  Color color = Colors.indigo,
  IconData icon = Icons.menu_book,
  String category = 'Health',
  List<String> courses = const [],
}) => Habit(
  id: name,
  name: name,
  color: color,
  iconCodePoint: icon.codePoint,
  iconFamily: 'MaterialIcons',
  category: category,
  type: type,
  targetValue: target,
  unit: unit,
  comparator: comparator,
  frequencyType: frequency,
  weekDays: weekDays,
  intervalDays: work,
  frequencyGoal: goal,
  frequencyPeriod: period,
  startDate: start ?? DateTime(2025, 1, 6),
  endDate: end,
  createdAt: DateTime(2025, 1, 6),
  last7: days,
  archived: archived,
  connectedCourseIds: courses,
);

class _Backup implements HabitBackup {
  _Backup(this.habit, this.index);

  final Habit habit;
  final int index;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// keeps habits in a list and tells every listener, like the real one does with hive
class MemoryHabits implements HabitService {
  MemoryHabits([List<Habit> habits = const []]) : all = [...habits];

  List<Habit> all;
  final orders = <List<String>>[];
  final logs = <(String, String, double)>[];
  final categories = <HabitCategory>[];
  final _changes = StreamController<void>.broadcast();

  // writes wait here when a test wants them slow
  Completer<void>? gate;

  void tell() => _changes.add(null);

  Habit named(String id) => all.firstWhere((habit) => habit.id == id);

  @override
  Stream<void> get historyUpdates => _changes.stream;

  Stream<List<Habit>> _where(bool archived) {
    List<Habit> now() => [
      for (final habit in all)
        if (habit.archived == archived) habit,
    ];
    late final StreamController<List<Habit>> controller;
    StreamSubscription<void>? changes;
    controller = StreamController(
      onListen: () {
        controller.add(now());
        changes = _changes.stream.listen((_) => controller.add(now()));
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }

  @override
  Stream<List<Habit>> habitsStream(String userId) => _where(false);

  @override
  Stream<List<Habit>> archivedHabitsStream(String userId) => _where(true);

  void put(String id, Habit Function(Habit habit) edit) {
    all = [for (final habit in all) habit.id == id ? edit(habit) : habit];
    tell();
  }

  @override
  Future<void> toggleCompletion({
    required String userId,
    required Habit habit,
    required DateTime date,
    required bool completed,
    double? value,
  }) async {
    final amount = completed ? value ?? 1 : 0.0;
    logs.add((habit.id, dateKey(date), amount));
    await gate?.future;
    put(habit.id, (habit) {
      final days = {...habit.last7}..remove(dateKey(date));
      if (amount > 0) days[dateKey(date)] = amount;
      return habit.copyWith(last7: days);
    });
  }

  @override
  Future<void> archiveHabit(String userId, String habitId) async =>
      put(habitId, (habit) => habit.copyWith(archived: true));

  @override
  Future<void> unarchiveHabit(String userId, String habitId) async =>
      put(habitId, (habit) => habit.copyWith(archived: false));

  @override
  Future<HabitBackup?> deleteHabit(String userId, String habitId) async {
    final index = all.indexWhere((habit) => habit.id == habitId);
    final habit = all.removeAt(index);
    tell();
    return _Backup(habit, index);
  }

  @override
  Future<HabitBackup?> resetHabitProgress(String userId, String habitId) async {
    final backup = _Backup(named(habitId), all.indexOf(named(habitId)));
    put(habitId, (habit) => habit.copyWith(last7: {}));
    return backup;
  }

  @override
  Future<void> restoreHabit(
    String userId,
    String habitId,
    HabitBackup backup,
  ) async {
    final (:habit, :index) = switch (backup as _Backup) {
      _Backup(:final habit, :final index) => (habit: habit, index: index),
    };
    all
      ..removeWhere((other) => other.id == habitId)
      ..insert(index, habit);
    tell();
  }

  @override
  Future<void> setHabitOrder(String userId, List<String> ids) async {
    orders.add(ids);
    await gate?.future;
    all = [
      for (final id in ids) ...all.where((habit) => habit.id == id),
      ...all.where((habit) => !ids.contains(habit.id)),
    ];
    tell();
  }

  @override
  Future<Habit?> createHabit(String userId, Habit habit) async {
    await gate?.future;
    if (habit.id.isNotEmpty) {
      put(habit.id, (_) => habit);
      return habit;
    }
    final created = habit.copyWith(id: habit.name);
    all.add(created);
    tell();
    return created;
  }

  @override
  Stream<List<HabitCategory>> getCategories(String uid) =>
      Stream.value(categories);

  @override
  Future<void> createCategory(String uid, HabitCategory category) async =>
      categories.add(category);

  @override
  Future<void> deleteCategory(String uid, String categoryId) async =>
      categories.removeWhere((category) => category.id == categoryId);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final courses = [
  course('c1', 'Calculus II'),
  course('c2', 'General Physics I'),
  course('c3', 'Programming Principles'),
];

Future<void> pumpHabits(
  WidgetTester tester,
  MemoryHabits habits, {
  Widget home = const HabitsScreen(),
  Size size = const Size(390, 844),
  Brightness brightness = Brightness.light,
  double textScale = 1,
  bool isReduced = false,
  Locale locale = const Locale('en'),
  FakeSync? sync,
  FakeAuth? auth,
  FakeState? state,
}) async {
  tester.view
    ..devicePixelRatio = 2
    ..physicalSize = size * 2
    ..padding = const FakeViewPadding(top: 94, bottom: 68)
    ..viewPadding = const FakeViewPadding(top: 94, bottom: 68);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthController>.value(value: auth ?? FakeAuth()),
        ChangeNotifierProvider<AppState>.value(
          value: state ?? FakeState(courses: courses),
        ),
        ChangeNotifierProvider<SyncService>.value(value: sync ?? FakeSync()),
        Provider<HabitService>.value(value: habits),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: NumerTheme.build(
          seed: const Color.fromARGB(255, 68, 138, 255),
          brightness: brightness,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: isReduced,
          ),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
