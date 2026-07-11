import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';
import 'package:numer_app/shared/widgets/bar_row.dart';
import 'package:numer_app/shared/widgets/figure_text.dart';
import 'package:numer_app/shared/widgets/progress_bar.dart';

import '../models/stats_models.dart';
import '../stats_labels.dart';

const _barsHeight = 120.0;

// a short day does not fill the chart
const _leastFull = 60 * 60;

class PeriodTotal extends StatelessWidget {
  const PeriodTotal({super.key, required this.period});

  final StatsPeriod period;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final change = comparison(l10n, period);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FigureText(
          parts: durationParts(l10n, period.total),
          numberStyle: context.text.figureLarge,
          unitStyle: context.text.figureSmall,
        ),
        if (change != null)
          Padding(
            padding: const EdgeInsets.only(top: NumerSpace.xs),
            child: Text(
              change,
              style: context.text.item.copyWith(
                fontWeight: FontWeight.w400,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class PeriodBars extends StatelessWidget {
  const PeriodBars({
    super.key,
    required this.period,
    required this.now,
    required this.onTap,
  });

  final StatsPeriod period;
  final DateTime now;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bars = period.bars;
    final range = period.range;
    final seconds = [for (final bar in bars) bar.seconds];
    return BarRow(
      // a new period starts from the floor again
      key: ValueKey((range, period.start)),
      values: seconds,
      full: math.max(_leastFull, seconds.reduce(math.max)),
      height: _barsHeight,
      barWidth: 24,
      accent: period.shift != 0
          ? null
          : range == Range.year
          ? now.month - 1
          : now.calendarDaysSince(period.start),
      labels: [for (final bar in bars) barLabel(l10n, range, bar.date)],
      semanticLabels: [for (final bar in bars) barName(l10n, range, bar)],
      onTap: (index) => onTap(bars[index].date),
    );
  }
}

class PeriodCourses extends StatelessWidget {
  const PeriodCourses({
    super.key,
    required this.period,
    required this.courses,
    required this.onOpen,
  });

  final StatsPeriod period;
  final List<Course> courses;
  final ValueChanged<Course> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    int secondsOf(Course course) => period.byCourse[course.id] ?? 0;
    final studied = courses.where((course) => secondsOf(course) > 0).toList()
      ..sort((a, b) => secondsOf(b).compareTo(secondsOf(a)));
    if (studied.isEmpty) return const SizedBox.shrink();
    final most = secondsOf(studied.first);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.studyCoursesTitle, style: context.text.heading),
        ),
        const SizedBox(height: NumerSpace.sm),
        for (final course in studied)
          NumerPressable(
            onTap: () => onOpen(course),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _name(context, l10n, course, secondsOf(course)),
                  const SizedBox(height: NumerSpace.sm),
                  ProgressBar(
                    value: secondsOf(course) / most,
                    color: course.color,
                    hasTrack: false,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _name(
    BuildContext context,
    AppLocalizations l10n,
    Course course,
    int seconds,
  ) => MergeSemantics(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(course.name, style: context.text.itemStrong)),
        const SizedBox(width: NumerSpace.md),
        Text(formatDuration(l10n, seconds), style: _muted(context)),
      ],
    ),
  );
}

class PeriodDays extends StatelessWidget {
  const PeriodDays({super.key, required this.period});

  final StatsPeriod period;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        _line(
          context,
          l10n.statsAverageDay,
          formatDuration(l10n, period.averageDay),
        ),
        Divider(
          height: 1,
          thickness: 1,
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
        _line(context, l10n.bestDay, bestDayName(l10n, period)),
      ],
    );
  }

  Widget _line(BuildContext context, String title, String value) =>
      MergeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: NumerSpace.sm),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    title,
                    style: context.text.rowTitle.copyWith(
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                    ),
                  ),
                ),
                const SizedBox(width: NumerSpace.md),
                Expanded(
                  flex: 3,
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: _muted(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

TextStyle _muted(BuildContext context) => context.text.itemStrong.copyWith(
  color: Theme.of(context).colorScheme.onSurfaceVariant,
);
