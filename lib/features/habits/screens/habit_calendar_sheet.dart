import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/core/day_watch.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/swipe_row.dart';
import 'package:numer_app/shared/widgets/word_choice.dart';

import '../board/habit_feed.dart';
import '../calendar/habit_day_cell.dart';
import '../calendar/habit_months.dart';
import '../create/habit_sheet_frame.dart';
import '../data/habit_service.dart';
import '../habit_actions.dart';
import '../habit_dates.dart';
import '../models/habit.dart';
import '../models/habit_progress.dart';
import '../widgets/habit_colors.dart';
import '../widgets/habit_text.dart';

// the months of one habit, a tap on a day marks it
class HabitCalendarSheet extends StatefulWidget {
  const HabitCalendarSheet({super.key, this.now = DateTime.now});

  final DateTime Function() now;

  @override
  State<HabitCalendarSheet> createState() => _HabitCalendarSheetState();
}

class _HabitCalendarSheetState extends State<HabitCalendarSheet> with DayWatch {
  late final HabitFeed _feed;
  List<Habit> _habits = const [];
  String? _chosenId;
  late DateTime _today = clock().startOfDay;

  @override
  DateTime Function() get clock => widget.now;

  @override
  void initState() {
    super.initState();
    _feed = HabitFeed(
      context.read<HabitService>(),
      context.read<SyncService>(),
      (live, _) {
        if (mounted) setState(() => _habits = live);
      },
    )..follow(context.read<AuthController>().currentUser?.uid ?? '');
  }

  @override
  void dispose() {
    _feed.dispose();
    super.dispose();
  }

  @override
  void onNewDay() => setState(() => _today = clock().startOfDay);

  // the chosen one may be deleted on another device meanwhile
  Habit? get _habit =>
      _habits.where((habit) => habit.id == _chosenId).firstOrNull ??
      _habits.firstOrNull;

  // of all habits, so another choice stays on the same month
  DateTime get _first {
    var first = _today;
    for (final habit in _habits) {
      if (habit.startDate.isBefore(first)) first = habit.startDate;
    }
    return first;
  }

  @override
  Widget build(BuildContext context) {
    final habit = _habit;
    final weekStart = context.select<AppState, WeekStart>(
      (state) => state.weekStart,
    );
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HabitGrabber(),
          Flexible(
            child: NumerSheetScroll(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (habit != null) _chooser(context, habit),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      habitSheetSide,
                      NumerSpace.sm,
                      habitSheetSide,
                      NumerSpace.sm,
                    ),
                    child: HabitMonths(
                      first: _first,
                      last: _today,
                      weekStart: weekStart,
                      summary: (month) => _summary(context, habit, month),
                      day: (context, day) =>
                          _day(context, habit, day, weekStart),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chooser(BuildContext context, Habit chosen) {
    final scheme = Theme.of(context).colorScheme;
    return SwipeRow(
      side: habitSheetSide,
      isCentred: true,
      selected: _habits.indexOf(chosen),
      spacing: NumerSpace.sm,
      children: [
        for (final habit in _habits)
          WordChoice(
            label: habit.name,
            isSelected: habit.id == chosen.id,
            color: habitInk(scheme, habit.color),
            onTap: () => setState(() => _chosenId = habit.id),
          ),
      ],
    );
  }

  String _summary(BuildContext context, Habit? habit, DateTime month) {
    if (habit == null) return '';
    final l10n = AppLocalizations.of(context)!;
    var (done, asked) = (0, 0);
    final length = DateTime(month.year, month.month + 1, 0).day;
    for (var date = 0; date < length; date++) {
      final day = month.addDays(date);
      if (day.isAfter(_today)) break;
      final isDone = habit.isDoneOn(day);
      if (isDone) done++;
      if (isDone || habit.isScheduledFor(day)) asked++;
    }
    if (asked == 0) return '';
    // so many times a week asks for no particular day
    if (habit.rule.isByPeriod) return l10n.homeHabitDays(done);
    return l10n.habitDaysDone(done, asked);
  }

  Widget _day(
    BuildContext context,
    Habit? habit,
    DateTime day,
    WeekStart weekStart,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final name = habitDayName(l10n, day);
    if (habit == null) {
      return HabitDayCell(
        day: day.day,
        color: Theme.of(context).colorScheme.primary,
        isDone: false,
        isStarted: false,
        joinsBefore: false,
        joinsAfter: false,
        isToday: day == _today,
        label: name,
        onTap: null,
      );
    }
    bool isDone(DateTime day) => !day.isAfter(_today) && habit.isDoneOn(day);
    final done = isDone(day);
    final column = weekStartOffset(day, weekStart);
    final last = DateTime(day.year, day.month + 1, 0).day;
    final canMark = habit.isScheduledFor(day) && !day.isAfter(_today);
    return HabitDayCell(
      day: day.day,
      color: habit.color,
      isDone: done,
      isStarted: !done && habit.amountOn(day) > 0,
      joinsBefore: done && column > 0 && day.day > 1 && isDone(day.addDays(-1)),
      joinsAfter:
          done && column < 6 && day.day < last && isDone(day.addDays(1)),
      isToday: day == _today,
      label: '$name, ${done ? l10n.habitStateDone : l10n.habitStateNotDone}',
      onTap: canMark
          ? () => unawaited(markHabitDay(context, habit, day))
          : null,
    );
  }
}
