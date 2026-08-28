import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/sheet_frame.dart';
import 'package:numer_app/shared/widgets/sheet_morph.dart';

import '../course.dart';
import '../course_format.dart';
import 'course_form.dart';

const _usualCredits = 6.0;

// one way a new course can begin, told which course it is
typedef CourseStart = ({String label, void Function(String id) onChosen});

Future<void> showAddCourseSheet(
  BuildContext context, {
  Future<void> Function(String id)? onAdded,
  Widget Function(Course course)? next,
  List<CourseStart> starts = const [],
}) => showNumerFormSheet<void>(
  context,
  builder: (_) => AddCourseSheet(onAdded: onAdded, next: next, starts: starts),
);

class AddCourseSheet extends StatefulWidget {
  const AddCourseSheet({
    super.key,
    this.onAdded,
    this.next,
    this.starts = const [],
  });

  final Future<void> Function(String id)? onAdded;

  // what the sheet turns into with the new course, without it the sheet closes
  final Widget Function(Course course)? next;

  // each is a button that adds the course, a check adds it without them
  final List<CourseStart> starts;

  @override
  State<AddCourseSheet> createState() => _AddCourseSheetState();
}

class _AddCourseSheetState extends State<AddCourseSheet> {
  Course? _added;

  Future<void> _save(CourseDraft draft, [CourseStart? start]) async {
    final navigator = Navigator.of(context);
    final course = _course(draft);
    await context.read<AppState>().addCourse(course);
    await widget.onAdded?.call(course.id);
    if (!mounted) return;
    start?.onChosen(course.id);
    if (widget.next == null) return navigator.pop();
    setState(() => _added = course);
  }

  Course _course(CourseDraft draft) => Course(
    id: '${DateTime.now().millisecondsSinceEpoch}_${math.Random().nextInt(9999)}',
    name: draft.name,
    day: 'Mon',
    start: '09:00',
    end: '10:00',
    colorValue: draft.color.toARGB32(),
    credits: draft.credits ?? _usualCredits,
  );

  @override
  Widget build(BuildContext context) {
    final added = _added;
    return SheetMorph(
      child: added != null
          ? KeyedSubtree(
              key: const ValueKey('next'),
              child: widget.next!(added),
            )
          : SheetFrame(
              key: const ValueKey('form'),
              child: CourseForm(
                title: AppLocalizations.of(context)!.addCourse,
                color: courseColorChoices.first,
                credits: _usualCredits,
                // without credits it could not be graded
                hasGrades: () => true,
                starts: [
                  for (final start in widget.starts)
                    (
                      label: start.label,
                      onSave: (draft) => _save(draft, start),
                    ),
                ],
                onSave: _save,
              ),
            ),
    );
  }
}
