import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../create/habit_month_grid.dart';
import '../habit_dates.dart';
import '../models/habit.dart';
import '../models/habit_progress.dart';
import '../widgets/habit_colors.dart';
import '../widgets/habit_ring.dart';
import '../widgets/habit_text.dart';

const _circle = 32.0;

// seven days of a habit, from the week it began to the next one
class HabitWeekCard extends StatefulWidget {
  const HabitWeekCard({
    super.key,
    required this.habit,
    required this.today,
    required this.shown,
    required this.weekStart,
    required this.onDay,
  });

  final Habit habit;
  final DateTime today;

  // the day whose week opens first
  final DateTime shown;
  final WeekStart weekStart;
  final ValueChanged<DateTime> onDay;

  @override
  State<HabitWeekCard> createState() => _HabitWeekCardState();
}

class _HabitWeekCardState extends State<HabitWeekCard> {
  late DateTime _first = _startOf(widget.shown);

  DateTime _startOf(DateTime day) =>
      day.startOfDay.addDays(-weekStartOffset(day, widget.weekStart));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final last = _first.addDays(6);
    final isCurrent = _first == _startOf(widget.today);
    final format = DateFormat('d MMM', l10n.localeName);
    VoidCallback? go(int days, bool isOpen) =>
        isOpen ? () => setState(() => _first = _first.addDays(days)) : null;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(NumerRadius.tile),
      ),
      padding: const EdgeInsets.fromLTRB(4, 4, 4, NumerSpace.md),
      child: Column(
        children: [
          Row(
            children: [
              HabitArrow(
                icon: Icons.chevron_left_rounded,
                label: l10n.habitWeekLast,
                onTap: go(-7, _first.isAfter(_startOf(widget.habit.startDate))),
              ),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.habitDateRange(
                      format.format(_first),
                      format.format(last),
                    ),
                    textAlign: TextAlign.center,
                    style: context.text.labelStrong.copyWith(
                      color: isCurrent
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              HabitArrow(
                icon: Icons.chevron_right_rounded,
                label: l10n.habitWeekNext,
                onTap: go(7, !_first.isAfter(_startOf(widget.today))),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NumerSpace.md),
            child: Row(
              children: [
                for (var index = 0; index < DateTime.daysPerWeek; index++)
                  Expanded(child: _day(context, _first.addDays(index))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _day(BuildContext context, DateTime day) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final habit = widget.habit.asOf(day);
    final amount = habit.amountOn(day);
    final isDone = widget.habit.isDoneOn(day, today: widget.today);
    final isDue = widget.habit.isScheduledFor(day);
    final canLog = isDue && !day.isAfter(widget.today);
    final isToday = day == widget.today;
    final state = isDone
        ? l10n.habitStateDone
        : !isDue
        ? l10n.habitStateRest
        : habit.type == HabitType.yesNo
        ? l10n.habitStateNotDone
        : habitAmount(l10n, habit, amount);
    return NumerPressable(
      semanticLabel: '${habitDayName(l10n, day)}, $state',
      onTap: canLog ? () => widget.onDay(day) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NumerSpace.xs),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                DateFormat.E(l10n.localeName).format(day),
                style: context.text.micro.copyWith(
                  color: isToday ? scheme.onSurface : null,
                  fontWeight: isToday ? FontWeight.w700 : null,
                ),
              ),
            ),
            const SizedBox(height: NumerSpace.xs),
            Container(
              width: _circle,
              height: _circle,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: !isDue && amount <= 0
                    ? null
                    : isDone || amount > 0
                    ? habitTint(scheme, habit.color)
                    : scheme.surfaceContainerHigh,
              ),
              child: HabitRing(
                color: habitInk(scheme, habit.color),
                share: habit.shareOf(amount),
                isDone: isDone,
                size: _circle,
                stroke: 3,
                hasTrack: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
