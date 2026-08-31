import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/core/day_watch.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../board/habit_feed.dart';
import '../create/habit_form_parts.dart';
import '../create/habit_month_grid.dart';
import '../create/habit_sheet_frame.dart';
import '../data/habit_service.dart';
import '../models/habit.dart';
import '../models/habit_day_summary.dart';
import '../models/habit_progress.dart';
import '../widgets/habit_ring.dart';
import '../widgets/habit_text.dart';
import '../widgets/habits_due_on.dart';

const _circle = 38.0;

// how much of each day was done, and what the chosen day held
class HabitCalendarSheet extends StatefulWidget {
  const HabitCalendarSheet({super.key, this.now = DateTime.now});

  final DateTime Function() now;

  @override
  State<HabitCalendarSheet> createState() => _HabitCalendarSheetState();
}

class _HabitCalendarSheetState extends State<HabitCalendarSheet> with DayWatch {
  late final HabitFeed _feed;
  List<Habit>? _habits;
  late DateTime _today = clock().startOfDay;
  late DateTime _selected = _today;
  late DateTime _month = monthOf(_today);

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

  // the first month with anything in it, days may be logged before a start
  DateTime get _first {
    var first = _today;
    for (final habit in _habits ?? const <Habit>[]) {
      if (habit.startDate.isBefore(first)) first = habit.startDate;
    }
    return first;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
          const SizedBox(height: NumerSpace.sm),
          Flexible(
            child: NumerSheetScroll(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  habitSheetSide,
                  0,
                  habitSheetSide,
                  NumerSpace.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.habitsCalendarTitle,
                        textAlign: TextAlign.center,
                        style: context.text.figure,
                      ),
                    ),
                    const SizedBox(height: NumerSpace.md),
                    _monthCard(context, weekStart),
                    const SizedBox(height: NumerSpace.xl),
                    ..._chosen(context, l10n, weekStart),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _monthCard(BuildContext context, WeekStart weekStart) => Container(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(NumerRadius.tile),
    ),
    padding: const EdgeInsets.fromLTRB(NumerSpace.lg, 8, 8, NumerSpace.sm),
    child: HabitMonthGrid(
      month: _month,
      first: _first,
      last: _today,
      weekStart: weekStart,
      onMonth: (month) => setState(() => _month = month),
      day: (context, day) => _day(context, day, weekStart),
    ),
  );

  Widget _day(BuildContext context, DateTime day, WeekStart weekStart) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final isFuture = day.isAfter(_today);
    final (:done, :total) = isFuture
        ? (done: 0, total: 0)
        : summarizeHabitsForDay(
            _habits ?? const [],
            day,
            mondayFirst: weekStart == WeekStart.monday,
          );
    final isFull = total > 0 && done == total;
    final isSelected = day == _selected;
    return NumerPressable(
      semanticLabel: total == 0
          ? habitDayName(l10n, day)
          : l10n.habitDayShare(habitDayName(l10n, day), done, total),
      selected: isSelected,
      onTap: isFuture
          ? null
          : () {
              HapticFeedback.selectionClick();
              setState(() => _selected = day);
            },
      child: Center(
        child: Container(
          width: _circle,
          height: _circle,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFull ? scheme.primary.withValues(alpha: 0.25) : null,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (total > 0 && !isFull)
                HabitRing(
                  color: scheme.primary,
                  share: done / total,
                  isDone: false,
                  size: _circle,
                  stroke: 3,
                ),
              Center(
                child: FittedBox(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 2,
                          color: isSelected
                              ? scheme.onSurface
                              : scheme.onSurface.withValues(alpha: 0),
                        ),
                      ),
                    ),
                    child: Text(
                      '${day.day}',
                      style:
                          (isSelected
                                  ? context.text.itemStrong
                                  : context.text.item)
                              .copyWith(
                                color: scheme.onSurface.withValues(
                                  alpha: isFuture ? 0.38 : 1,
                                ),
                              ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _chosen(
    BuildContext context,
    AppLocalizations l10n,
    WeekStart weekStart,
  ) {
    final due = habitsDueOn(_habits ?? const [], _selected, weekStart);
    final done = due.where((habit) => habit.isDoneOn(_selected)).length;
    final quiet = context.text.item.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return [
      Row(
        children: [
          Expanded(
            child: Text(
              upperFirst(habitDayName(l10n, _selected)),
              style: context.text.heading,
            ),
          ),
          if (due.isNotEmpty)
            Text(l10n.homeCountOf('$done', '${due.length}'), style: quiet),
        ],
      ),
      const SizedBox(height: NumerSpace.sm),
      if (due.isEmpty && _habits != null)
        Text(l10n.habitNothingDue, style: quiet),
      for (final habit in due)
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: MergeSemantics(
            child: Row(
              children: [
                HabitDot(habit.color),
                const SizedBox(width: NumerSpace.md),
                Expanded(child: Text(habit.name, style: context.text.item)),
                const SizedBox(width: NumerSpace.md),
                Text(_state(l10n, habit), style: quiet),
              ],
            ),
          ),
        ),
    ];
  }

  String _state(AppLocalizations l10n, Habit habit) {
    final then = habit.asOf(_selected);
    final amount = habit.amountOn(_selected);
    if (then.isMet(amount)) return l10n.habitStateDone;
    if (amount <= 0 || then.type == HabitType.yesNo) {
      return l10n.habitStateNotDone;
    }
    return habitAmount(l10n, then, amount);
  }
}
