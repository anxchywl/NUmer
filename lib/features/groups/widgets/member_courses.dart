import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';

import '../models/group_statistics.dart';

const _dot = 12.0;
const _barHeight = 4.0;
const _padding = EdgeInsets.symmetric(horizontal: 18);
const _totalPadding = EdgeInsets.only(top: NumerSpace.xl, bottom: 8);
const _waitingCourses = 3;

class MemberCourses extends StatelessWidget {
  const MemberCourses({super.key, required this.stats});

  final MemberSubjectStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final courses = [
      ...stats.subjectStats.values.where((course) => course.seconds > 0),
    ]..sort((a, b) => b.seconds.compareTo(a.seconds));
    return Padding(
      padding: _padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NumerSpace.lg,
        children: [
          Padding(
            padding: _totalPadding,
            child: Text(
              '${l10n.total}: ${formatDuration(l10n, stats.totalSeconds)}',
              textAlign: TextAlign.center,
              style: context.text.itemStrong.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final course in courses) _course(context, l10n, course),
        ],
      ),
    );
  }

  Widget _course(
    BuildContext context,
    AppLocalizations l10n,
    SubjectStat course,
  ) {
    final color = Color(course.colorValue);
    return MergeSemantics(
      child: Row(
        children: [
          Container(
            width: _dot,
            height: _dot,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: NumerSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: NumerSpace.xs,
              children: [
                Text(course.name, style: context.text.itemStrong),
                _bar(context, color, course.seconds / stats.totalSeconds),
              ],
            ),
          ),
          const SizedBox(width: NumerSpace.md),
          Text(
            formatDuration(l10n, course.seconds),
            style: context.text.itemStrong.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(BuildContext context, Color color, double share) => ClipRRect(
    borderRadius: BorderRadius.circular(NumerRadius.full),
    child: ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: SizedBox(
        height: _barHeight,
        width: double.infinity,
        child: FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: share.clamp(0, 1),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(NumerRadius.full),
            ),
          ),
        ),
      ),
    ),
  );
}

class MemberCoursesSkeleton extends StatelessWidget {
  const MemberCoursesSkeleton({super.key});

  @override
  Widget build(BuildContext context) => NumerSkeletonShape(
    child: Padding(
      padding: _padding,
      child: Column(
        spacing: NumerSpace.lg,
        children: [
          Padding(
            padding: _totalPadding,
            child: NumerSkeletonLine(context.text.itemStrong, width: 112),
          ),
          for (var i = 0; i < _waitingCourses; i++) _course(context),
        ],
      ),
    ),
  );

  Widget _course(BuildContext context) => Row(
    children: [
      const NumerSkeletonBox.circle(_dot),
      const SizedBox(width: NumerSpace.md),
      Expanded(
        child: Column(
          spacing: NumerSpace.xs,
          children: [
            NumerSkeletonLine(context.text.itemStrong, share: 0.6),
            const NumerSkeletonBox(width: double.infinity, height: _barHeight),
          ],
        ),
      ),
      const SizedBox(width: NumerSpace.md),
      NumerSkeletonLine(context.text.itemStrong, width: 48),
    ],
  );
}
