import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';

import '../../grid/home_widget.dart';
import '../home_face_frame.dart';
import 'session_clock.dart';
import 'today_face_data.dart';
import 'today_ring.dart';

const _mediumCourses = 2;
const _largeCourses = 3;

class TodayFaceView extends StatelessWidget {
  const TodayFaceView({
    super.key,
    required this.data,
    required this.size,
    this.onOpen,
  });

  final TodayFaceData data;
  final HomeWidgetSize size;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) => HomeFaceFrame(
    size: size,
    onTap: onOpen,
    semanticLabel: _semantics(AppLocalizations.of(context)!),
    child: Padding(
      padding: const EdgeInsets.all(NumerSpace.lg),
      child: switch (size) {
        HomeWidgetSize.small => Center(child: _ring(120, showsClock: true)),
        HomeWidgetSize.medium => _medium(context),
        HomeWidgetSize.large => _large(context),
      },
    ),
  );

  Widget _ring(double size, {bool showsClock = false}) =>
      _press(TodayRing(data: data, size: size, showsClock: showsClock));

  Widget _press(Widget child) => HomeFaceBounce(onTap: onOpen, child: child);

  Widget _medium(BuildContext context) {
    final session = data.session;
    final gap = SizedBox(
      height: session == null ? NumerSpace.md : NumerSpace.sm,
    );
    return Row(
      children: [
        _ring(120),
        const SizedBox(width: NumerSpace.lg),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, course)
                  in data.studied.take(_mediumCourses).indexed) ...[
                if (index > 0) gap,
                _course(context, course, nameLines: 1),
              ],
              if (session != null) ...[
                if (data.studied.isNotEmpty) gap,
                _sessionLine(context, session),
              ] else if (data.studied.isEmpty)
                Text(_emptyLine(context), style: context.text.item),
            ],
          ),
        ),
      ],
    );
  }

  Widget _large(BuildContext context) {
    final session = data.session;
    final courses = data.studied.take(_largeCourses);
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: _ring(168)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (courses.isNotEmpty)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (index, course) in courses.indexed) ...[
                    if (index > 0) const SizedBox(width: NumerSpace.md),
                    Expanded(child: _course(context, course, nameLines: 2)),
                  ],
                ],
              ),
            if (session != null) ...[
              if (courses.isNotEmpty) const SizedBox(height: NumerSpace.lg),
              _sessionLine(context, session),
            ] else if (courses.isEmpty)
              Text(
                _emptyLine(context),
                textAlign: TextAlign.center,
                style: context.text.item,
              ),
          ],
        ),
      ],
    );
  }

  String _emptyLine(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return data.hasCourses ? l10n.homeNoStudyToday : l10n.homeNoCourses;
  }

  Widget _course(
    BuildContext context,
    TodayCourse course, {
    required int nameLines,
  }) => _press(
    IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 3,
            decoration: BoxDecoration(
              color: course.color,
              borderRadius: BorderRadius.circular(NumerRadius.full),
            ),
          ),
          const SizedBox(width: NumerSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatDuration(AppLocalizations.of(context)!, course.seconds),
                  maxLines: 1,
                  style: context.text.itemStrong,
                ),
                const SizedBox(height: 2),
                Text(
                  course.name,
                  maxLines: nameLines,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.label.copyWith(
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _sessionLine(BuildContext context, TodaySession session) => Row(
    children: [
      Expanded(
        child: Text(
          AppLocalizations.of(context)!.homeSessionNow(session.courseName),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.label.copyWith(fontWeight: FontWeight.w400),
        ),
      ),
      const SizedBox(width: NumerSpace.sm),
      SessionClock(session: session, style: context.text.heading),
    ],
  );

  String _semantics(AppLocalizations l10n) {
    final session = data.session;
    final studied = formatDuration(l10n, data.totalSeconds);
    return [
      l10n.today,
      data.goalSeconds > 0
          ? l10n.homeCountOf(studied, formatDuration(l10n, data.goalSeconds))
          : studied,
      if (data.isGoalReached) l10n.homeGoalReached,
      if (!data.hasCourses) l10n.homeNoCourses,
      for (final course in data.studied)
        '${course.name} ${formatDuration(l10n, course.seconds)}',
      if (session != null) l10n.homeSessionNow(session.courseName),
    ].join(', ');
  }
}
