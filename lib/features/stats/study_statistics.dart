import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'data/stats_loader.dart';
import 'models/stats_models.dart';
import 'widgets/period_range_selector.dart';
import 'widgets/period_view.dart';

// study time by week, month or year, a part of a page that scrolls
class StudyStatistics extends StatefulWidget {
  const StudyStatistics({
    super.key,
    required this.onOpenCourse,
    @visibleForTesting this.clock = DateTime.now,
  });

  final void Function(BuildContext context, Course course) onOpenCourse;
  final DateTime Function() clock;

  @override
  State<StudyStatistics> createState() => _StudyStatisticsState();
}

class _StudyStatisticsState extends State<StudyStatistics>
    with StudyLoader<StudyStatistics, StatsPeriod> {
  Range _range = Range.week;
  int _shift = 0;

  @override
  Future<StatsPeriod> loadStudy(AppState state) => loadStats(
    range: _range,
    shift: _shift,
    weekStart: state.weekStart,
    courseIds: {for (final course in state.courses) course.id},
    now: widget.clock(),
  );

  void _show(Range range, int shift) {
    _range = range;
    _shift = shift;
    refreshStudy();
  }

  bool _hasEarlier(StatsPeriod period) =>
      !period.start.addDays(-1).isBefore(statsMinDate);

  void _openBar(StatsPeriod period, DateTime date) {
    final now = widget.clock();
    if (date.isAfter(now)) return;
    if (period.range != Range.year) return _openDay(date);
    _show(
      Range.month,
      (date.year - now.year) * DateTime.monthsPerYear + date.month - now.month,
    );
  }

  void _openDay(DateTime day) {
    final start = day.startOfDay;
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            HistoryScreen(startLocal: start, endLocal: start.addDays(1)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final period = study;
    if (period == null) return const SizedBox.shrink();
    return AnimatedSize(
      duration: NumerMotion.of(context, NumerMotion.slow),
      curve: NumerMotion.enter,
      alignment: Alignment.topCenter,
      child: _period(context, period),
    );
  }

  Widget _period(BuildContext context, StatsPeriod period) {
    final courses = context.watch<AppState>().courses;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            AppLocalizations.of(context)!.statistics,
            style: context.text.heading,
          ),
        ),
        const SizedBox(height: NumerSpace.md),
        PeriodRangeControl(
          range: period.range,
          onSetRange: (range) => _show(range, 0),
        ),
        const SizedBox(height: NumerSpace.sm),
        PeriodNavigator(
          period: period,
          onPrevious: _hasEarlier(period)
              ? () => _show(_range, _shift - 1)
              : null,
          onNext: period.shift < 0
              ? () => _show(_range, math.min(0, _shift + 1))
              : null,
        ),
        PeriodTotal(period: period),
        const SizedBox(height: NumerSpace.xl),
        PeriodBars(
          period: period,
          now: widget.clock(),
          onTap: (date) => _openBar(period, date),
        ),
        const SizedBox(height: NumerSpace.xl),
        PeriodCourses(
          period: period,
          courses: courses,
          onOpen: (course) => widget.onOpenCourse(context, course),
        ),
        PeriodDays(period: period),
      ],
    );
  }
}
