import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';
import 'package:numer_app/shared/widgets/figure_text.dart';
import 'package:numer_app/shared/widgets/progress_bar.dart';

// this week of one course against its goal, a tap changes the goal
class CourseWeek extends StatelessWidget {
  const CourseWeek({super.key, required this.course, required this.seconds});

  final Course course;

  // null until it is read
  final int? seconds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final goal = (weeklyGoalHours(context.watch<AppState>(), course) * 3600)
        .round();
    final done = seconds ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.homeWeekTitle, style: context.text.heading),
        ),
        NumerPressable(
          onTap: () => openCourseGoalPopup(context, course),
          child: Padding(
            padding: const EdgeInsets.only(top: NumerSpace.md, bottom: 14),
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: 6,
                    children: [
                      FigureText(
                        parts: durationParts(l10n, done),
                        numberStyle: context.text.figure,
                        unitStyle: context.text.heading,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          goal > 0
                              ? l10n.courseGoalOf(formatDuration(l10n, goal))
                              : l10n.courseSetGoal,
                          style: context.text.item.copyWith(
                            fontWeight: FontWeight.w400,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (goal > 0) ...[
                    const SizedBox(height: NumerSpace.sm),
                    ProgressBar(value: done / goal),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
