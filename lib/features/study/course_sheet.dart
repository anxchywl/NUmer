import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/sessions/sessions.dart'
    show activeSessionInfo;
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/sheet_frame.dart';
import 'package:numer_app/shared/widgets/sheet_morph.dart';
import 'package:numer_app/shared/widgets/sheet_steps_scope.dart';

import 'course_body.dart';
import 'course_grade.dart';
import 'course_sheet_header.dart';
import 'course_step.dart';
import 'marks/course_marks.dart';
import 'marks/mark_form.dart';
import 'marks/syllabus_import.dart';
import 'marks/syllabus_review.dart';
import 'marks/work_draft.dart';
import 'marks/work_form.dart';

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
  final _steps = <CourseStep>[];

  // what the edit form held when the goal took its place
  EditDraft? _edit;

  // read from a file and not saved yet
  List<WorkItem> _draft = const [];
  bool _isClosing = false;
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

  void _go(CourseStep step) => setState(() => _steps.add(step));

  void _openEdit() {
    _edit = null;
    _go(const EditStep());
  }

  void _back() => setState(() {
    if (_steps.isNotEmpty) _steps.removeLast();
  });

  void _home() => setState(_steps.clear);

  bool get _hasCredits => (_course.credits ?? 0) > 0;

  void _show(CourseHalf half) {
    final uid = readGradesUid(context);
    if (half == CourseHalf.grades && !_hasCredits) {
      showAppMessage(
        context,
        AppLocalizations.of(context)!.courseCreditsFirst,
        isError: true,
      );
      _openEdit();
      return;
    }
    // what is remembered is there at once, the write may finish later
    unawaited(context.read<GradesStore>().setHalf(uid, _course.id, half));
    setState(() {});
  }

  // a course that was never switched opens where it has something
  CourseHalf _halfOf(AppState state, String uid, CourseResult? result) {
    final last = context.read<GradesStore>().half(uid, _course.id);
    if (last != null && (last == CourseHalf.time || _hasCredits)) return last;
    if (state.minutesFor(_course.id) > 0) return CourseHalf.time;
    if (result != null && (result.isChosen || result.work.isNotEmpty)) {
      return CourseHalf.grades;
    }
    return CourseHalf.time;
  }

  // the way back is the caller's, it stays on the step when nothing was saved
  Future<bool> _save(
    Future<GradeSaved> Function(GradesStore store, String uid, String semester)
    write, {
    required String failure,
  }) async {
    if (_isSaving) return false;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isSaving = true);
    final saved = await write(
      context.read<GradesStore>(),
      readGradesUid(context),
      semesterNameOn(l10n, DateTime.now()),
    );
    if (!mounted) return false;
    setState(() => _isSaving = false);
    if (saved == GradeSaved.done) {
      HapticFeedback.lightImpact();
      return true;
    }
    showAppMessage(
      context,
      saved == GradeSaved.stillSyncing ? l10n.gradesStillSyncing : failure,
      isError: true,
    );
    return false;
  }

  // null takes the grade away and the course can be studied again
  Future<void> _setLetter(String? letter) async {
    final isSaved = await _save(
      (store, uid, semester) =>
          store.setLetter(uid, _course.id, letter, newSemesterName: semester),
      failure: AppLocalizations.of(context)!.gradesSaveFailed,
    );
    if (isSaved) _home();
  }

  Future<bool> _saveWork({
    List<WorkItem> put = const [],
    Set<String> remove = const {},
  }) => _save(
    (store, uid, semester) => store.saveWork(
      uid,
      _course.id,
      put: put,
      remove: remove,
      newSemesterName: semester,
    ),
    failure: AppLocalizations.of(context)!.workSaveFailed,
  );

  Future<void> _saveItem(WorkItem item) async {
    if (await _saveWork(put: [item])) _back();
  }

  void _saveDraftItem(WorkItem item) {
    _draft = putWork(_draft, item);
    _back();
  }

  Future<void> _saveDraft() async {
    if (await _saveWork(put: _draft)) _home();
  }

  Future<void> _deleteItem(WorkItem item) async {
    final l10n = AppLocalizations.of(context)!;
    final isSure = await showNumerConfirm(
      context,
      title: l10n.courseDeleteTitle(item.name),
      confirmLabel: l10n.delete,
      destructive: true,
    );
    if (!isSure || !mounted) return;
    if (await _saveWork(remove: {item.id})) _home();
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
    final result = grades?.courseResult(_course.id);
    // a course is not changed under its own session
    final step = isRunning ? null : _steps.lastOrNull;
    final page =
        (step == null ||
                (grades == null && step is! EditStep && step is! GoalStep)
            ? null
            : _step(step, result)) ??
        _main(state, result, isRunning: isRunning, hasGrades: grades != null);
    final isStep = page.key is ValueKey<CourseStep>;
    return SheetStepsScope(
      onBack: isStep ? _back : null,
      isBusy: _isSaving,
      child: SheetFrame(child: SheetMorph(child: page)),
    );
  }

  // null once what it was about is gone
  Widget? _step(CourseStep step, CourseResult? result) {
    final work = result?.work ?? const <WorkItem>[];
    WorkItem? find(List<WorkItem> work, String? id) =>
        work.where((item) => item.id == id).firstOrNull;
    final key = ValueKey(step);
    switch (step) {
      case EditStep():
        return EditCourseForm(
          key: key,
          course: _course,
          draft: _edit,
          onGoal: (draft) {
            _edit = draft;
            _go(const GoalStep());
          },
          onBack: _back,
          onSaved: _back,
        );
      case GoalStep():
        return CourseGoalForm(
          key: key,
          course: _course,
          onBack: _back,
          onSaved: _back,
        );
      case LettersStep():
        return GradeLetters(
          key: key,
          result: result,
          onPick: _setLetter,
          // a completed course has its own button for it
          onRemove: result != null && result.isChosen && !result.isCompleted
              ? () => _setLetter(null)
              : null,
          onBack: _isSaving ? null : _back,
        );
      case SyllabusStep():
        return SyllabusImport(
          key: key,
          uid: watchGradesUid(context),
          onBack: _back,
          onByHand: _byHand,
          onRead: (found) {
            _draft = found;
            _go(const ReviewStep());
          },
        );
      case ReviewStep():
        return SyllabusReview(
          key: key,
          work: _draft,
          isSaving: _isSaving,
          onBack: _back,
          onOpen: (item) => _go(WorkStep(itemId: item.id, isDraft: true)),
          onAdd: () => _go(const WorkStep(isDraft: true)),
          onSave: _saveDraft,
        );
      case MarkStep(:final itemId):
        final item = find(work, itemId);
        if (item == null) return null;
        return MarkForm(
          key: key,
          item: item,
          isSaving: _isSaving,
          onBack: _back,
          onEdit: () => _go(WorkStep(itemId: itemId)),
          onSave: (score, maximum) => _saveItem(item.marked(score, maximum)),
        );
      case WorkStep(:final itemId, :final isDraft):
        final list = isDraft ? _draft : work;
        final item = find(list, itemId);
        if (itemId != null && item == null) return null;
        return WorkForm(
          key: key,
          item: item,
          others: dropWork(list, itemId),
          mayExceed: isDraft,
          isSaving: _isSaving,
          onBack: _back,
          onSave: isDraft ? _saveDraftItem : _saveItem,
          onDelete: item == null
              ? null
              : isDraft
              ? () => _dropDraftItem(item)
              : () => _deleteItem(item),
        );
    }
  }

  void _dropDraftItem(WorkItem item) {
    _draft = dropWork(_draft, item.id);
    _back();
  }

  // the file is out of the way, the first assignment leads back to the course
  void _byHand() => setState(
    () => _steps
      ..clear()
      ..add(const WorkStep()),
  );

  Widget _main(
    AppState state,
    CourseResult? result, {
    required bool isRunning,
    required bool hasGrades,
  }) {
    // a session that was already running when the letter came may still end
    final isCompleted = !isRunning && (result?.isCompleted ?? false);
    final half = isRunning || !hasGrades
        ? CourseHalf.time
        : _halfOf(state, watchGradesUid(context), result);
    return Column(
      key: const ValueKey('course'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NumerSpace.md,
      children: [
        CourseSheetHeader(
          course: _course,
          isRunning: isRunning,
          onEdit: _openEdit,
          onDelete: _delete,
          half: half,
          letter: result?.letter,
          onSwap: hasGrades && !isCompleted
              ? () => _show(
                  half == CourseHalf.time ? CourseHalf.grades : CourseHalf.time,
                )
              : null,
        ),
        CourseBody(
          course: _course,
          place: isCompleted
              ? Alignment.center
              : (result?.work ?? const []).isEmpty
              ? null
              : Alignment.topCenter,
          instead: isCompleted
              ? _grade(result!)
              : half == CourseHalf.grades
              ? _marks(result)
              : null,
        ),
      ],
    );
  }

  Widget _grade(CourseResult result) => CourseGrade(
    key: const ValueKey('completed'),
    result: result,
    onChange: _isSaving ? null : () => _go(const LettersStep()),
    onRemove: _isSaving ? null : () => _setLetter(null),
  );

  Widget _marks(CourseResult? result) => CourseMarks(
    key: const ValueKey('marks'),
    result: result,
    onSyllabus: context.read<SyllabusReader>().isAvailable
        ? () => _go(const SyllabusStep())
        : null,
    onAdd: () => _go(const WorkStep()),
    onOpen: (item) => _go(MarkStep(item.id)),
    onLetter: () => _go(const LettersStep()),
  );
}
