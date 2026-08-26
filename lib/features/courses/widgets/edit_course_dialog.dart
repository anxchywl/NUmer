import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/grade_storage.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';
import 'package:numer_app/shared/widgets/value_row.dart';

import '../course.dart';
import '../course_goal.dart';
import 'course_goal_popup.dart';
import 'course_sheet.dart';

Future<void> showEditCourseDialog(BuildContext context, Course course) {
  final state = context.read<AppState>();
  Course live() =>
      state.courses.firstWhere((c) => c.id == course.id, orElse: () => course);
  bool hasGrades() => GradeStorage.hasCourseGrade(course.id);
  final opened = live();
  final isHidden = ValueNotifier(opened.hiddenFromLeaderboard);
  return showNumerFormSheet<void>(
    context,
    builder: (context) => CourseSheet(
      title: AppLocalizations.of(context)!.editCourse,
      name: opened.name,
      color: opened.color,
      credits: opened.credits ?? 0,
      hasGrades: hasGrades,
      rows: [_GoalRow(opened), _HiddenRow(isHidden)],
      onSave: (draft) {
        // a grade may have come from another device while the sheet was open
        final losesGrades = draft.credits == 0 && hasGrades();
        return state.updateCourse(
          live().copyWith(
            name: draft.name,
            colorValue: draft.color.toARGB32(),
            credits: losesGrades ? null : draft.credits,
            hiddenFromLeaderboard: isHidden.value,
          ),
        );
      },
    ),
  );
}

class _GoalRow extends StatelessWidget {
  const _GoalRow(this.course);

  final Course course;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final hours = weeklyGoalHours(state, course);
    if (hours <= 0 || state.progressView == ProgressView.off) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    return ValueRow(
      title: l10n.goalWeeklyTitle,
      value: formatDuration(l10n, (hours * 3600).round()),
      onTap: () => openCourseGoalPopup(context, course),
    );
  }
}

// saved with the rest of the form
class _HiddenRow extends StatelessWidget {
  const _HiddenRow(this.isHidden);

  final ValueNotifier<bool> isHidden;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: isHidden,
    builder: (context, value, _) => MergeSemantics(
      child: Row(
        spacing: NumerSpace.md,
        children: [
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.hideFromLeaderboard,
              style: context.text.itemStrong,
            ),
          ),
          Switch(value: value, onChanged: (next) => isHidden.value = next),
        ],
      ),
    ),
  );
}
