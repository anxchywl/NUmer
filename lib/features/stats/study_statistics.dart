import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/features/courses/courses.dart';

import 'data/stats_loader.dart';
import 'models/stats_models.dart';
import 'widgets/period_courses.dart';
import 'widgets/period_range_selector.dart';
import 'widgets/period_view.dart';

// study time by week, month or year, a part of a page that scrolls
class StudyStatistics extends StatefulWidget {
  const StudyStatistics({
    super.key,
    required this.onOpenCourse,
    this.includes,
    this.opensOn,
    @visibleForTesting this.clock = DateTime.now,
  });

  final void Function(BuildContext context, Course course) onOpenCourse;

  // all courses without it
  final bool Function(String courseId)? includes;

  // the period shown first and after a change of the range, now without it
  final DateTime? opensOn;
  final DateTime Function() clock;

  @override
  State<StudyStatistics> createState() => _StudyStatisticsState();
}

class _StudyStatisticsState extends State<StudyStatistics>
    with StudyLoader<StudyStatistics, StatsPeriod> {
  Range _range = Range.week;
  late int _shift = _shiftOf(_range);

  // of the chosen column, null shows the whole period
  DateTime? _selected;
  final _coursesKey = GlobalKey();
  double _coursesHeight = 0;

  int _shiftOf(Range range) => switch (widget.opensOn) {
    null => 0,
    final day => shiftTo(
      day,
      widget.clock(),
      range,
      context.read<AppState>().weekStart,
    ),
  };

  // the courses can be others now
  @override
  void didUpdateWidget(StudyStatistics oldWidget) {
    super.didUpdateWidget(oldWidget);
    refreshStudy();
  }

  @override
  Future<StatsPeriod> loadStudy(AppState state) => loadStats(
    range: _range,
    shift: _shift,
    weekStart: state.weekStart,
    courseIds: {
      for (final course in state.courses)
        if (widget.includes?.call(course.id) ?? true) course.id,
    },
    now: widget.clock(),
  );

  void _show(Range range, int shift) {
    _range = range;
    _shift = shift;
    _selected = null;
    refreshStudy();
  }

  bool _hasEarlier(StatsPeriod period) =>
      !period.start.addDays(-1).isBefore(statsMinDate);

  void _tapBar(StatsBar bar) {
    if (bar.date == _selected) return setState(() => _selected = null);
    _select(bar);
  }

  void _select(StatsBar bar) {
    final isEmptyPeriod = study?.total == 0;
    if (isEmptyPeriod ||
        bar.date == _selected ||
        bar.date.isAfter(widget.clock())) {
      return;
    }
    HapticFeedback.selectionClick();
    // a short day must not pull the page from under the finger
    if (_selected == null) {
      _coursesHeight = _coursesKey.currentContext?.size?.height ?? 0;
    }
    setState(() => _selected = bar.date);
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
    final bar = period.bars.where((bar) => bar.date == _selected).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PeriodRangeControl(
          range: period.range,
          onSetRange: (range) => _show(range, _shiftOf(range)),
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
        PeriodTotal(period: period, bar: bar),
        const SizedBox(height: NumerSpace.xl),
        PeriodBars(
          period: period,
          now: widget.clock(),
          selected: bar,
          onTap: _tapBar,
          onSlide: _select,
        ),
        const SizedBox(height: NumerSpace.xl),
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: bar == null ? 0 : _coursesHeight,
          ),
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: 1,
            child: PeriodCourses(
              key: _coursesKey,
              period: period,
              bar: bar,
              courses: courses,
              onOpen: (course) => widget.onOpenCourse(context, course),
            ),
          ),
        ),
      ],
    );
  }
}
