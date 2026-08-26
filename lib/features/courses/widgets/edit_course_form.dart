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
import 'course_form.dart';

class EditCourseForm extends StatefulWidget {
  const EditCourseForm({
    super.key,
    required this.course,
    required this.onBack,
    required this.onSaved,
  });

  final Course course;
  final VoidCallback onBack;
  final VoidCallback onSaved;

  @override
  State<EditCourseForm> createState() => _EditCourseFormState();
}

class _EditCourseFormState extends State<EditCourseForm> {
  late final Course _opened = widget.course;
  late bool _isHidden = _opened.hiddenFromLeaderboard;

  bool _hasGrades() => GradeStorage.hasCourseGrade(_opened.id);

  Future<void> _save(CourseDraft draft) async {
    final state = context.read<AppState>();
    final live = state.courses.firstWhere(
      (course) => course.id == _opened.id,
      orElse: () => _opened,
    );
    // a grade may have come from another device while the form was open
    final losesGrades = draft.credits == 0 && _hasGrades();
    await state.updateCourse(
      live.copyWith(
        name: draft.name,
        colorValue: draft.color.toARGB32(),
        credits: losesGrades ? null : draft.credits,
        hiddenFromLeaderboard: _isHidden,
      ),
    );
    if (mounted) widget.onSaved();
  }

  @override
  Widget build(BuildContext context) => CourseForm(
    title: AppLocalizations.of(context)!.editCourse,
    name: _opened.name,
    color: _opened.color,
    credits: _opened.credits ?? 0,
    hasGrades: _hasGrades,
    onBack: widget.onBack,
    onSave: _save,
    rows: [
      _GoalRow(_opened),
      _HiddenRow(
        isHidden: _isHidden,
        onChanged: (next) => setState(() => _isHidden = next),
      ),
    ],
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
  const _HiddenRow({required this.isHidden, required this.onChanged});

  final bool isHidden;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      spacing: NumerSpace.md,
      children: [
        Expanded(
          child: Text(
            AppLocalizations.of(context)!.hideFromLeaderboard,
            style: context.text.itemStrong,
          ),
        ),
        Switch(value: isHidden, onChanged: onChanged),
      ],
    ),
  );
}
