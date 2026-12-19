import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/day_watch.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../../grid/home_widget.dart';
import '../home_face.dart';
import '../home_face_frame.dart';
import 'habits_face_data.dart';
import 'habits_face_view.dart';

class HabitsFace extends StatefulWidget {
  const HabitsFace({super.key, required this.size, required this.actions});

  final HomeWidgetSize size;
  final HomeActions actions;

  @override
  State<HabitsFace> createState() => _HabitsFaceState();
}

class _HabitsFaceState extends State<HabitsFace> with DayWatch {
  late final SyncService _sync;
  StreamSubscription<List<Habit>>? _watch;
  String? _uid;
  List<Habit>? _habits;
  Set<String> _shown = const {};

  @override
  void initState() {
    super.initState();
    _sync = context.read<SyncService>()..addAfterPullListener(_reload);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = context.watch<AuthController>().currentUser?.uid ?? '';
    if (uid == _uid) return;
    _uid = uid;
    if (uid.isNotEmpty) _habits = null;
    _listen();
  }

  @override
  void dispose() {
    _sync.removeAfterPullListener(_reload);
    _watch?.cancel();
    super.dispose();
  }

  @override
  void onNewDay() => setState(() {});

  void _listen() {
    _watch?.cancel();
    // home outlives the account by a moment when it is signed out
    if (_uid!.isEmpty) return;
    _watch = context.read<HabitService>().habitsStream(_uid!).listen((habits) {
      if (mounted) setState(() => _habits = habits);
    });
  }

  // a pull writes habits to hive without telling an open stream
  Future<void> _reload() async {
    if (mounted) _listen();
  }

  void _toggle(String id) {
    final habit = _habits?.where((habit) => habit.id == id).firstOrNull;
    if (habit != null) toggleHabit(context, habit, clock());
  }

  @override
  Widget build(BuildContext context) {
    final weekStart = context.select<AppState, WeekStart>(
      (state) => state.weekStart,
    );
    final habits = _habits;
    if (habits == null) {
      return HomeFaceFrame(
        size: widget.size,
        onTap: widget.actions.openHabits,
        semanticLabel: AppLocalizations.of(context)!.habitsNavLabel,
        child: const SizedBox.expand(),
      );
    }
    final data = habitsFaceDataOf(habits, clock(), weekStart, _shown);
    _shown = {for (final item in data.shown) item.id};
    return HabitsFaceView(
      data: data,
      size: widget.size,
      onOpen: widget.actions.openHabits,
      onToggle: _toggle,
      onAdd: () => showAddHabitSheet(context),
    );
  }
}

HabitsFaceData habitsFaceDataOf(
  List<Habit> habits,
  DateTime now,
  WeekStart weekStart,
  Set<String> shownBefore,
) {
  final today = now.startOfDay;
  final key = dateKey(today);
  return HabitsFaceData(
    hasHabits: habits.isNotEmpty,
    shown: pickHabits([
      for (final habit in habitsDueOn(habits, today, weekStart))
        _itemOf(habit, habit.last7[key] ?? 0, today, weekStart),
    ], shownBefore),
    week: [
      for (var ago = 6; ago >= 0; ago--)
        summarizeHabitsForDay(
          habits,
          today.addDays(-ago),
          mondayFirst: weekStart == WeekStart.monday,
        ),
    ],
  );
}

HabitFaceItem _itemOf(
  Habit habit,
  double amount,
  DateTime today,
  WeekStart weekStart,
) {
  final rule = habit.ruleOn(today);
  return HabitFaceItem(
    id: habit.id,
    name: habit.name,
    amount: amount,
    target: rule.target,
    type: rule.type,
    comparator: rule.comparator,
    unit: rule.unit,
    streak: habitStreaks(
      habit,
      habitKeptKeys(habit, today),
      today,
      mondayFirst: weekStart == WeekStart.monday,
    ).current,
    streakPeriod: rule.isByPeriod ? rule.period : null,
  );
}

class HabitsFaceExample extends StatelessWidget {
  const HabitsFaceExample({super.key, required this.size});

  final HomeWidgetSize size;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: HabitsFaceView(
      data: habitsExample(AppLocalizations.of(context)!),
      size: size,
    ),
  );
}

HabitsFaceData habitsExample(AppLocalizations l10n) => HabitsFaceData(
  hasHabits: true,
  shown: [
    HabitFaceItem(
      id: 'read',
      name: l10n.homeExampleHabitRead,
      amount: 1,
      target: 1,
      streak: 12,
    ),
    HabitFaceItem(
      id: 'gym',
      name: l10n.homeExampleHabitGym,
      amount: 1,
      target: 1,
      streak: 5,
      streakPeriod: HabitPeriod.week,
    ),
    HabitFaceItem(
      id: 'water',
      name: l10n.homeExampleHabitWater,
      amount: 5,
      target: 8,
      type: HabitType.numeric,
      streak: 3,
    ),
    HabitFaceItem(
      id: 'notes',
      name: l10n.homeExampleHabitNotes,
      amount: 0,
      target: 1,
    ),
  ],
  week: const [
    (done: 1, total: 4),
    (done: 4, total: 4),
    (done: 2, total: 4),
    (done: 4, total: 4),
    (done: 4, total: 4),
    (done: 3, total: 4),
    (done: 2, total: 4),
  ],
);
