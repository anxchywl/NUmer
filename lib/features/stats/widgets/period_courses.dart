import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';
import 'package:numer_app/shared/widgets/progress_bar.dart';

import '../models/stats_models.dart';

// the courses of the period, or of its chosen column
class PeriodCourses extends StatelessWidget {
  const PeriodCourses({
    super.key,
    required this.period,
    required this.bar,
    required this.courses,
    required this.onOpen,
  });

  final StatsPeriod period;
  final StatsBar? bar;
  final List<Course> courses;
  final ValueChanged<Course> onOpen;

  @override
  Widget build(BuildContext context) {
    final whole = period.byCourse;
    final shown = bar?.byCourse ?? whole;
    final most = shown.values.fold(1, math.max);
    // the order of the period stays, so the rows do not jump under the finger
    final known = {for (final course in courses) course.id: course};
    final studied = whole.keys.toList()
      ..sort((a, b) => whole[b]!.compareTo(whole[a]!));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final id in studied)
          _Folding(
            key: ValueKey(id),
            isOpen: shown[id] != null,
            child: _row(context, known[id], shown[id] ?? 0, most),
          ),
      ],
    );
  }

  // null for a session that reached this device before its course
  Widget _row(BuildContext context, Course? course, int seconds, int most) {
    final l10n = AppLocalizations.of(context)!;
    final time = formatDuration(l10n, seconds);
    final name = course?.name ?? l10n.courseFallback;
    final text = context.text.itemStrong;
    return NumerPressable(
      onTap: course == null ? null : () => onOpen(course),
      semanticLabel: '$name, $time',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: NumerSpace.sm,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: NumerSpace.md,
              children: [
                Expanded(child: Text(name, style: text)),
                Text(
                  time,
                  style: text.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            ProgressBar(
              value: seconds / most,
              color: course?.color ?? Theme.of(context).colorScheme.outline,
              hasTrack: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _Folding extends StatelessWidget {
  const _Folding({super.key, required this.isOpen, required this.child});

  final bool isOpen;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(end: isOpen ? 1 : 0),
    duration: NumerMotion.of(context, NumerMotion.slow),
    curve: NumerMotion.enter,
    builder: (context, open, child) => open == 0
        ? const SizedBox.shrink()
        : ClipRect(
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: open,
              child: FadeTransition(
                opacity: AlwaysStoppedAnimation(open),
                child: child,
              ),
            ),
          ),
    child: child,
  );
}
