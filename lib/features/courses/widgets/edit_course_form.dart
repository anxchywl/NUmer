import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/storage/grade_storage.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';

import '../course.dart';
import '../course_goal.dart';
import 'course_form.dart';

// everything in the form that is not saved yet
typedef EditDraft = ({CourseDraft course, bool isHidden});

class EditCourseForm extends StatefulWidget {
  const EditCourseForm({
    super.key,
    required this.course,
    this.draft,
    required this.onGoal,
    this.semester,
    this.onSemester,
    required this.onBack,
    required this.onSaved,
  });

  final Course course;

  // what it held before the goal took its place
  final EditDraft? draft;
  final ValueChanged<EditDraft> onGoal;

  // null where there is nothing to choose from
  final String? semester;
  final ValueChanged<EditDraft>? onSemester;
  final VoidCallback onBack;
  final VoidCallback onSaved;

  @override
  State<EditCourseForm> createState() => _EditCourseFormState();
}

class _EditCourseFormState extends State<EditCourseForm> {
  late final Course _opened = widget.course;
  late bool _isHidden = widget.draft?.isHidden ?? _opened.hiddenFromLeaderboard;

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
    draft: widget.draft?.course,
    color: _opened.color,
    credits: _opened.credits ?? 0,
    hasGrades: _hasGrades,
    onBack: widget.onBack,
    onSave: _save,
    rows: (draft) => [
      _GoalRow(
        course: _opened,
        onTap: () => widget.onGoal((course: draft, isHidden: _isHidden)),
      ),
      if (widget.semester case final semester?)
        NumerValueRow(
          title: AppLocalizations.of(context)!.homeGpaSemester,
          value: semester,
          onTap: () =>
              widget.onSemester?.call((course: draft, isHidden: _isHidden)),
        ),
      _HiddenRow(
        isHidden: _isHidden,
        onChanged: (next) => setState(() => _isHidden = next),
      ),
    ],
  );
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({required this.course, required this.onTap});

  final Course course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final hours = weeklyGoalHours(state, course);
    if (hours <= 0 || state.progressView == ProgressView.off) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    return NumerValueRow(
      title: l10n.goalWeeklyTitle,
      value: formatDuration(l10n, (hours * 3600).round()),
      onTap: onTap,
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
