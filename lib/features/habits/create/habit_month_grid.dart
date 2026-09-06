import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../habit_dates.dart';

DateTime monthOf(DateTime day) => DateTime(day.year, day.month);

// one month with arrows, what a day looks like is up to its page
class HabitMonthGrid extends StatelessWidget {
  const HabitMonthGrid({
    super.key,
    required this.month,
    required this.first,
    required this.last,
    required this.weekStart,
    required this.onMonth,
    required this.day,
    this.isYearly = false,
  });

  final DateTime month;
  final DateTime first;
  final DateTime last;
  final WeekStart weekStart;
  final ValueChanged<DateTime> onMonth;
  final Widget Function(BuildContext context, DateTime day) day;

  // any year, so neither the year nor its weekdays are named
  final bool isYearly;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasYear = !isYearly && month.year != DateTime.now().year;
    final name = DateFormat(
      hasYear ? 'LLLL y' : 'LLLL',
      l10n.localeName,
    ).format(month);
    final lead = isYearly ? 0 : weekStartOffset(month, weekStart);
    final length = DateTime(month.year, month.month + 1, 0).day;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  toBeginningOfSentenceCase(name, l10n.localeName),
                  style: context.text.heading,
                ),
              ),
            ),
            HabitArrow(
              icon: Icons.chevron_left_rounded,
              label: l10n.habitPreviousMonth,
              onTap: month.isAfter(monthOf(first))
                  ? () => onMonth(DateTime(month.year, month.month - 1))
                  : null,
            ),
            HabitArrow(
              icon: Icons.chevron_right_rounded,
              label: l10n.habitNextMonth,
              onTap: month.isBefore(monthOf(last))
                  ? () => onMonth(DateTime(month.year, month.month + 1))
                  : null,
            ),
          ],
        ),
        if (!isYearly) HabitWeekdays(weekStart: weekStart),
        for (var from = 1 - lead; from <= length; from += 7)
          Row(
            children: [
              for (var date = from; date < from + 7; date++)
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: date < 1 || date > length
                        ? null
                        : day(context, month.addDays(date - 1)),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class HabitWeekdays extends StatelessWidget {
  const HabitWeekdays({super.key, required this.weekStart});

  final WeekStart weekStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final week = weekDatesFor(DateTime(2026, 1, 7), weekStart);
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NumerSpace.xs),
        child: Row(
          children: [
            for (final day in week)
              Expanded(
                child: Text(
                  DateFormat.EEEEE(l10n.localeName).format(day),
                  textAlign: TextAlign.center,
                  style: context.text.micro,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class HabitArrow extends StatelessWidget {
  const HabitArrow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => NumerPressable(
    semanticLabel: label,
    onTap: onTap,
    child: SizedBox.square(
      dimension: 48,
      child: Icon(
        icon,
        color: Theme.of(
          context,
        ).colorScheme.onSurface.withValues(alpha: onTap == null ? 0.38 : 1),
      ),
    ),
  );
}
