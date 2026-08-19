import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/sessions/sessions.dart';

import 'course_sheet_header.dart';
import 'study_grades.dart';

Future<void> openCourseSheet(BuildContext context, Course course) =>
    showNumerFormSheet<void>(
      context,
      builder: (_) => CourseSheet(course: course),
    );

Future<void> openCourseGradesSheet(BuildContext context, Course course) =>
    showNumerFormSheet<void>(
      context,
      builder: (_) => CourseSheet(course: course, isGrades: true),
    );

// the timer of a course, or its grades when it is opened from the gpa
class CourseSheet extends StatefulWidget {
  const CourseSheet({super.key, required this.course, this.isGrades = false});

  final Course course;
  final bool isGrades;

  @override
  State<CourseSheet> createState() => _CourseSheetState();
}

class _CourseSheetState extends State<CourseSheet> {
  late Course _course = widget.course;
  bool _isClosing = false;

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
    if (!await confirmDeleteCourse(context, _course) || !mounted) return;
    _isClosing = true;
    navigator.pop();
    await state.removeCourse(_course.id);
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
    final grades = StudyGrades.watch(
      context,
      state.courses,
      isVisible: isGpaVisible(context),
    );
    // an earlier course is not studied any more, a running one can be stopped
    final isOver = grades.earlier.contains(_course.id) && !isRunning;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: NumerSpace.md,
              children: [
                CourseSheetHeader(
                  course: _course,
                  isRunning: isRunning,
                  onDelete: _delete,
                ),
                if (widget.isGrades || isOver)
                  CourseGradesSection(
                    course: _course,
                    onSetCredits: isRunning
                        ? null
                        : () => showEditCourseDialog(context, _course),
                  )
                else
                  CourseTimerCard(course: _course),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
