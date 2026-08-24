import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/sheet_morph.dart';
import 'package:numer_app/shared/widgets/sheet_steps_scope.dart';
import 'package:numer_app/shared/widgets/value_row.dart';

import 'course_grade.dart';
import 'course_sheet_header.dart';

Future<void> openCourseSheet(BuildContext context, Course course) =>
    showNumerFormSheet<void>(
      context,
      builder: (_) => CourseSheet(course: course),
    );

class CourseSheet extends StatefulWidget {
  const CourseSheet({super.key, required this.course});

  final Course course;

  @override
  State<CourseSheet> createState() => _CourseSheetState();
}

class _CourseSheetState extends State<CourseSheet> {
  late Course _course = widget.course;
  bool _isClosing = false;

  // the letters stand in the place of the course
  bool _isGrading = false;
  bool _isSaving = false;

  // deleted on another device, or the account that owns it is gone
  void _closeLater() {
    if (_isClosing) return;
    _isClosing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isActive) return;
      // what was opened from here goes with it
      Navigator.of(context)
        ..popUntil((other) => identical(other, route))
        ..pop();
    });
  }

  Future<void> _delete() async {
    final state = context.read<AppState>();
    final navigator = Navigator.of(context);
    final isConfirmed = await confirmDeleteCourse(
      context,
      _course,
      closesSheet: true,
    );
    if (!isConfirmed || !mounted) return;
    _isClosing = true;
    navigator.pop();
    await state.removeCourse(_course.id);
  }

  void _grade() {
    if ((_course.credits ?? 0) <= 0) {
      showAppMessage(
        context,
        AppLocalizations.of(context)!.courseCreditsFirst,
        isError: true,
      );
      showEditCourseDialog(context, _course);
      return;
    }
    setState(() => _isGrading = true);
  }

  // null takes the grade away and the course can be studied again
  Future<void> _setLetter(String uid, String? letter) async {
    if (_isSaving) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isSaving = true);
    final saved = await context.read<GradesStore>().setLetter(
      uid,
      _course.id,
      letter,
      newSemesterName: semesterNameOn(l10n, DateTime.now()),
    );
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      if (saved == LetterSaved.done) _isGrading = false;
    });
    if (saved == LetterSaved.done) {
      HapticFeedback.lightImpact();
      return;
    }
    showAppMessage(
      context,
      saved == LetterSaved.stillSyncing
          ? l10n.gradesStillSyncing
          : l10n.gradesSaveFailed,
      isError: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final live = state.courses
        .where((course) => course.id == widget.course.id)
        .firstOrNull;
    // the sheet keeps what it showed while it slides away
    if (live == null) {
      _closeLater();
    } else {
      _course = live;
    }
    final isRunning = activeSessionInfo(state)?.id == _course.id;
    final grades = watchGrades(context);
    // a course is not graded under its own session
    final canGrade = grades != null && !isRunning;
    final isGrading = _isGrading && canGrade;
    return SheetStepsScope(
      onBack: isGrading ? () => setState(() => _isGrading = false) : null,
      isBusy: _isSaving,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: NumerSheetScroll(
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                NumerSpace.lg,
                0,
                NumerSpace.lg,
                NumerSpace.lg,
              ),
              child: SheetMorph(
                child: _step(
                  result: grades?.courseResult(_course.id),
                  isRunning: isRunning,
                  isGrading: isGrading,
                  canGrade: canGrade,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _step({
    required CourseResult? result,
    required bool isRunning,
    required bool isGrading,
    required bool canGrade,
  }) {
    final uid = watchGradesUid(context);
    if (isGrading) {
      return GradeLetters(
        key: const ValueKey('letters'),
        result: result,
        onPick: (letter) => _setLetter(uid, letter),
        // a completed course has its own button for it
        onRemove: result != null && result.isChosen && !result.isCompleted
            ? () => _setLetter(uid, null)
            : null,
        onBack: () => setState(() => _isGrading = false),
      );
    }
    // a session that was already running when the letter came may still end
    final isCompleted = !isRunning && (result?.isCompleted ?? false);
    return Column(
      key: ValueKey(isCompleted ? 'completed' : 'timer'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NumerSpace.md,
      children: [
        CourseSheetHeader(
          course: _course,
          isRunning: isRunning,
          onDelete: _delete,
        ),
        if (isCompleted)
          CourseGrade(
            result: result!,
            onChange: _isSaving ? null : _grade,
            onRemove: _isSaving ? null : () => _setLetter(uid, null),
          )
        else ...[
          CourseTimerCard(course: _course),
          if (canGrade) _gradeRow(result?.letter),
        ],
      ],
    );
  }

  Widget _gradeRow(String? letter) {
    final l10n = AppLocalizations.of(context)!;
    return NumerFocusFold(
      hidden: MediaQuery.viewInsetsOf(context).bottom > 0,
      child: ValueRow(
        title: l10n.courseGrade,
        value: letter ?? l10n.add,
        onTap: _grade,
      ),
    );
  }
}
