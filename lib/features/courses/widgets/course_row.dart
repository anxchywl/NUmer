import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';
import 'package:numer_app/shared/widgets/progress_bar.dart';

import '../course.dart';
import '../course_figures.dart';
import 'course_goal_popup.dart';
import 'credits_pill.dart';

const _sidePadding = 18.0;
const _dotSize = 44.0;
const _dotsWidth = 58.0;

class CourseRow extends StatelessWidget {
  const CourseRow({
    super.key,
    required this.course,
    required this.state,
    required this.figures,
    required this.letter,
    required this.onOpen,
    this.total,
  });

  final Course course;
  final AppState state;

  // null until they are read, their lines keep their height
  final CourseFigures? figures;
  final String? letter;
  final VoidCallback onOpen;

  // the seconds of a semester that is over, it has no goal any more
  final int? total;

  double? get _credits {
    final credits = course.credits ?? 0;
    final isShown =
        total == null && credits > 0 && state.progressView != ProgressView.off;
    return isShown ? credits : null;
  }

  int? get _goal => total == null ? goalSecondsShown(state, course) : null;

  bool get _hasSummary =>
      total != null || state.homeSummaryRange != HomeSummaryRange.off;

  @override
  Widget build(BuildContext context) {
    final credits = _credits;
    final l10n = AppLocalizations.of(context)!;
    return Stack(
      children: [
        NumerPressable(
          onTap: onOpen,
          style: NumerPressStyle.tile,
          semanticLabel: _spoken(l10n, context),
          child: Padding(
            padding: const EdgeInsets.only(left: _sidePadding),
            child: Row(
              children: [
                Container(
                  width: _dotSize,
                  height: _dotSize,
                  decoration: BoxDecoration(
                    color: course.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(child: _lines(context)),
                SizedBox(
                  width: _dotsWidth,
                  child: Icon(
                    Icons.more_horiz,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        // beside the row and not inside it, so each of them reacts alone
        if (credits != null)
          Positioned(
            top: 0,
            right: _dotsWidth,
            child: CreditsPill(
              credits: credits,
              onTap: () => openCourseGoalPopup(context, course),
            ),
          ),
      ],
    );
  }

  Widget _lines(BuildContext context) {
    final goal = _goal;
    final lines = <Widget>[
      _name(context),
      if (_hasSummary) _summary(context),
      if (goal != null) _progress(context, goal),
    ];
    final letter = this.letter;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _dotSize),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...lines.take(lines.length - 1),
            if (goal != null) _bar(goal),
            if (letter == null)
              lines.last
            else
              Row(
                children: [
                  Expanded(child: lines.last),
                  const SizedBox(width: NumerSpace.sm),
                  Text(letter, style: context.text.itemStrong),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _name(BuildContext context) {
    final credits = _credits;
    final style = context.text.rowTitle.copyWith(
      fontWeight: context.text.itemStrong.fontWeight,
      height: 22 / 16,
      letterSpacing: 0,
    );
    final name = Text(
      course.name,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    if (credits == null) return name;
    return LayoutBuilder(
      builder: (context, constraints) {
        final pill = CreditsPillFace.widthOf(context, credits);
        final room = constraints.maxWidth - pill - NumerSpace.sm;
        final isTight = _longestWord(context, style) > room;
        // the pill lies over the row, a name that would break in a word goes under it
        return Padding(
          padding: isTight
              ? EdgeInsets.only(
                  top: MediaQuery.textScalerOf(context).scale(NumerSpace.xl),
                )
              : EdgeInsetsDirectional.only(end: pill + NumerSpace.sm),
          child: name,
        );
      },
    );
  }

  double _longestWord(BuildContext context, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: course.name, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.minIntrinsicWidth;
    painter.dispose();
    return width;
  }

  String _spoken(AppLocalizations l10n, BuildContext context) {
    final goal = _goal;
    final seconds = figures?.progress[course.id] ?? 0;
    return [
      course.name,
      if (_hasSummary) _summaryText(l10n, context),
      if (goal != null) _progressText(l10n, goal),
      if (goal != null && figures != null && seconds >= goal)
        l10n.homeGoalReached,
      ?letter,
    ].where((part) => part.isNotEmpty).join(', ');
  }

  String _summaryText(AppLocalizations l10n, BuildContext context) {
    if (total case final total?) return unbrokenDuration(l10n, total);
    final figures = this.figures;
    if (figures == null) return '';
    final seconds = figures.summary[course.id] ?? 0;
    if (seconds == 0 && state.homeSummaryRange == HomeSummaryRange.today) {
      return l10n.courseNotStudiedToday;
    }
    return l10n.courseStudied(
      state.homeSummaryLabel(context),
      unbrokenDuration(l10n, seconds),
    );
  }

  String _progressText(AppLocalizations l10n, int goal) {
    final figures = this.figures;
    if (figures == null) return '';
    final done = unbrokenDuration(l10n, figures.progress[course.id] ?? 0);
    final whole = unbrokenDuration(l10n, goal);
    return state.progressView == ProgressView.day
        ? l10n.courseDayProgress(done, whole)
        : l10n.courseWeekProgress(done, whole);
  }

  Widget _summary(BuildContext context) => Text(
    _summaryText(AppLocalizations.of(context)!, context),
    style: _quiet(context),
  );

  Widget _bar(int goal) => Padding(
    padding: const EdgeInsets.only(top: NumerSpace.sm, bottom: 6),
    child: ProgressBar(value: (figures?.progress[course.id] ?? 0) / goal),
  );

  Widget _progress(BuildContext context, int goal) {
    final l10n = AppLocalizations.of(context)!;
    final text = _progressText(l10n, goal);
    final seconds = figures?.progress[course.id] ?? 0;
    return Row(
      children: [
        Flexible(child: Text(text, style: _quiet(context))),
        if (seconds >= goal) ...[
          const SizedBox(width: 6),
          Icon(
            Icons.check,
            size: 14,
            color: Theme.of(context).colorScheme.primary,
            semanticLabel: l10n.homeGoalReached,
          ),
        ],
      ],
    );
  }

  TextStyle _quiet(BuildContext context) =>
      context.text.label.copyWith(fontWeight: FontWeight.w400);
}
