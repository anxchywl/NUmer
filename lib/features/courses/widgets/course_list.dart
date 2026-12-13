import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../course.dart';
import '../course_order.dart';
import '../swipeable_course_item.dart';
import 'course_row.dart';

const _liftedScale = 1.03;

class CourseListSliver extends StatefulWidget {
  const CourseListSliver({
    super.key,
    required this.onOpenCourse,
    this.hidden = const {},
    this.marks = const {},
    this.unmarked,
    this.slide = const AlwaysStoppedAnimation(Offset.zero),
  });

  final ValueChanged<Course> onOpenCourse;

  // courses that are left out, and keep their place in the order
  final Set<String> hidden;

  // the grades by course
  final Map<String, CourseMark> marks;

  // what a course without a grade says instead
  final String? unmarked;

  // carries the rows in when the list is swapped for another
  final Animation<Offset> slide;

  @override
  State<CourseListSliver> createState() => _CourseListSliverState();
}

class _CourseListSliverState extends State<CourseListSliver> {
  void _reorder(
    AppState state,
    List<Course> shown,
    int oldIndex,
    int newIndex,
  ) {
    final (from, to) = reorderInAll(state.courses, shown, oldIndex, newIndex);
    // the state holds the new order at once and tells about it after saving
    setState(() => unawaited(state.reorderCourses(from, to)));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final shown = [
      for (final course in state.courses)
        if (!widget.hidden.contains(course.id)) course,
    ];
    return SliverReorderableList(
      itemCount: shown.length,
      onReorder: (oldIndex, newIndex) =>
          _reorder(state, shown, oldIndex, newIndex),
      proxyDecorator: _lifted,
      itemBuilder: (context, index) => _item(context, state, shown, index),
    );
  }

  Widget _item(
    BuildContext context,
    AppState state,
    List<Course> shown,
    int index,
  ) {
    final course = shown[index];
    return ReorderableDelayedDragStartListener(
      key: ValueKey(course.id),
      index: index,
      child: SlideTransition(
        position: widget.slide,
        child: SwipeableCourseItem(
          isLocked: activeSessionInfo(state)?.id == course.id,
          confirmDelete: () => confirmDeleteCourse(context, course),
          onDelete: () => state.removeCourse(course.id),
          child: CourseRow(
            course: course,
            mark: widget.marks[course.id],
            unmarked: widget.unmarked,
            onOpen: () => widget.onOpenCourse(course),
          ),
        ),
      ),
    );
  }

  Widget _lifted(Widget child, int index, Animation<double> animation) {
    final colors = Theme.of(context).colorScheme;
    final isStill = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = NumerMotion.enter.transform(animation.value);
        return Transform.scale(
          scale: isStill ? 1 : lerpDouble(1, _liftedScale, t),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(NumerRadius.tile),
              boxShadow: NumerShadow.lift(colors.shadow, t),
            ),
            child: child,
          ),
        );
      },
      // the dragged row is drawn in the overlay, above every material
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

Future<bool> confirmDeleteCourse(
  BuildContext context,
  Course course, {
  bool closesSheet = false,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showNumerConfirm(
    context,
    title: l10n.courseDeleteTitle(course.name),
    body: l10n.courseDeleteBody,
    confirmLabel: l10n.delete,
    destructive: true,
    closesSheet: closesSheet,
  );
}
