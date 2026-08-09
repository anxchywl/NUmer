import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/habits/habits.dart';

import '../data/habit_stats_loader.dart';
import '../models/stats_models.dart';
import 'habit_statistics.dart';

class HabitStatsSection extends StatefulWidget {
  const HabitStatsSection({super.key});

  @override
  State<HabitStatsSection> createState() => _HabitStatsSectionState();
}

class _HabitStatsSectionState extends State<HabitStatsSection> {
  final _pages = PageController(viewportFraction: 0.85);
  final _month = DateTime(DateTime.now().year, DateTime.now().month);
  late final StreamSubscription<void> _changes;

  Map<String, HabitStatsResult>? _stats;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _changes = context.read<HabitService>().historyUpdates.listen(
      (_) => setState(() => _stats = null),
    );
  }

  @override
  void dispose() {
    _pages.dispose();
    _changes.cancel();
    super.dispose();
  }

  Future<void> _load(List<Habit> habits) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    final mondayFirst = context.read<AppState>().weekStart == WeekStart.monday;
    final stats = {
      for (final habit in habits)
        if (!habit.archived)
          habit.id: await computeHabitStats(habit, mondayFirst: mondayFirst),
    };
    if (!mounted) return;
    setState(() {
      _stats = stats;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) => HabitStatistics(
    statsByHabit: _stats,
    loading: _isLoading,
    pageController: _pages,
    reportMonth: _month,
    onLoadStats: _load,
  );
}
