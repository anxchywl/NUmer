import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/class_timetable.dart';
import '../data/course_needs.dart';
import '../data/course_rules.dart';
import 'class_texts.dart';

// the seats of a course, what it asks for and who registers first
class CourseFacts extends StatelessWidget {
  const CourseFacts({
    super.key,
    required this.course,
    required this.rules,
    this.hasSeats = true,
  });

  final ClassCourse course;
  final CourseRules? rules;
  final bool hasSeats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rules = this.rules;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasSeats)
          for (final part in course.parts) _seats(l10n, part),
        if (rules == null)
          Padding(
            padding: const EdgeInsets.only(top: NumerSpace.lg),
            child: Text(
              l10n.courseRequirementsUnknown,
              style: context.text.label,
            ),
          )
        else ...[
          _needs(context, l10n, l10n.courseBefore, rules.before),
          _needs(context, l10n, l10n.courseTogether, rules.together),
          // after any of them the course is closed, so no choice is named
          _needs(
            context,
            l10n,
            l10n.courseInstead,
            rules.instead,
            isChoice: false,
          ),
          if (rules.hasPriorities) _priorities(context, l10n, rules),
        ],
      ],
    );
  }

  Widget _seats(AppLocalizations l10n, ClassPart part) {
    final left = part.sections.fold(0, (sum, one) => sum + one.seatsLeft);
    if (part.sections.isEmpty ||
        left == 0 && part.sections.any((one) => !one.hasSeats)) {
      return const SizedBox.shrink();
    }
    return FactRow(
      kindText(l10n, part.kind),
      end: left == 0 ? l10n.classFull : l10n.classSeatsLeft(left),
    );
  }

  Widget _needs(
    BuildContext context,
    AppLocalizations l10n,
    String title,
    String text, {
    bool isChoice = true,
  }) {
    if (text.isEmpty) return const SizedBox.shrink();
    final groups = needsOf(text);
    return _Fact(
      title,
      children: [
        if (groups == null)
          Text(text, style: context.text.item)
        else
          for (final group in groups) ...[
            if (isChoice && group.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: NumerSpace.xs),
                child: Text(l10n.courseAnyOf, style: context.text.label),
              ),
            for (final need in group)
              FactRow(
                need.code,
                under: need.title,
                end: need.isAtLeast
                    ? l10n.courseGradeFrom(need.grade)
                    : need.grade,
              ),
          ],
      ],
    );
  }

  Widget _priorities(
    BuildContext context,
    AppLocalizations l10n,
    CourseRules rules,
  ) => _Fact(
    l10n.coursePriorities,
    children: [
      for (final (index, who) in rules.priorities.indexed)
        if (who.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: NumerSpace.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: NumerSpace.xl,
                  child: Text('${index + 1}', style: context.text.itemStrong),
                ),
                Expanded(child: Text(who, style: context.text.item)),
              ],
            ),
          ),
    ],
  );
}

class _Fact extends StatelessWidget {
  const _Fact(this.title, {required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: NumerSpace.xl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: NumerSpace.xs),
          child: Text(title, style: context.text.heading),
        ),
        ...children,
      ],
    ),
  );
}

// what it is on the left, the short answer on the right
class FactRow extends StatelessWidget {
  const FactRow(this.text, {super.key, this.under = '', this.end = ''});

  final String text;
  final String under;
  final String end;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: NumerSpace.xs),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Text(
                text.replaceAll('/', '/\u200b'),
                style: context.text.itemStrong,
              ),
            ),
            if (end.isNotEmpty) ...[
              const SizedBox(width: NumerSpace.md),
              Expanded(
                flex: 2,
                child: Text(
                  end,
                  textAlign: TextAlign.end,
                  style: context.text.item,
                ),
              ),
            ],
          ],
        ),
        if (under.isNotEmpty) Text(under, style: context.text.label),
      ],
    ),
  );
}
