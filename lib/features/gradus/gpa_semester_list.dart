import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'current_semester_sheet.dart';
import 'grade_format.dart';
import 'grade_parts.dart';
import 'grades_overview.dart';

const double _dotSize = 12;
const double _rowHeight = 56;

class GpaSemesterList extends StatelessWidget {
  const GpaSemesterList({
    super.key,
    required this.semester,
    required this.onOpenCourse,
  });

  final SemesterResult semester;
  final void Function(String courseId) onOpenCourse;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: NumerSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: GradesLine(
              title: semesterTitle(l10n, semester),
              titleStyle: context.text.heading,
              value: _figures(l10n),
            ),
          ),
          for (final course in semester.courses)
            _CourseRow(course: course, onTap: () => onOpenCourse(course.id)),
          if (semester.courses.isEmpty)
            Text(l10n.noCoursesYet, style: gradesQuiet(context)),
        ],
      ),
    );
  }

  String _figures(AppLocalizations l10n) {
    final gpa = semester.gpa;
    if (semester.courses.isEmpty) return '';
    // before the first result nothing is attempted, the plain sum says more
    if (gpa == null) {
      return formatCredits(
        l10n,
        semester.courses.fold(0, (sum, course) => sum + course.credits),
      );
    }
    return l10n.gpaSemesterFigures(
      formatGpa(l10n.localeName, gpa),
      formatCredits(l10n, semester.credits),
    );
  }
}

class _CourseRow extends StatelessWidget {
  const _CourseRow({required this.course, required this.onTap});

  final CourseResult course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final (letter, colorValue) = (course.letter, course.colorValue);
    return NumerPressable(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _rowHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: NumerSpace.sm),
          child: Row(
            spacing: NumerSpace.md,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colorValue == null ? muted : Color(colorValue),
                  shape: BoxShape.circle,
                ),
                child: const SizedBox.square(dimension: _dotSize),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(course.name, style: context.text.itemStrong),
                    Text(
                      formatCredits(l10n, course.credits),
                      style: gradesQuiet(context),
                    ),
                  ],
                ),
              ),
              if (letter == null)
                Text(
                  l10n.gpaNoGrade,
                  style: context.text.item.copyWith(
                    fontWeight: FontWeight.w400,
                    color: muted,
                  ),
                )
              else
                Text(letter, style: context.text.figureSmall),
            ],
          ),
        ),
      ),
    );
  }
}
