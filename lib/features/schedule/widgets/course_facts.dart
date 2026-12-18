import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/class_timetable.dart';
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
          for (final part in course.parts)
            if (part.sections.any((one) => one.hasSeats))
              _seats(context, l10n, part),
        if (rules != null) ...[
          _fact(context, l10n.courseBefore, rules.before),
          _fact(context, l10n.courseTogether, rules.together),
          _fact(context, l10n.courseInstead, rules.instead),
          if (rules.hasPriorities) _priorities(context, l10n, rules),
        ],
      ],
    );
  }

  Widget _seats(BuildContext context, AppLocalizations l10n, ClassPart part) {
    final left = part.sections.fold(0, (sum, one) => sum + one.seatsLeft);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NumerSpace.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(kindText(l10n, part.kind), style: context.text.heading),
          ),
          Text(
            left == 0 ? l10n.classFull : l10n.classSeatsLeft(left),
            style: context.text.label,
          ),
        ],
      ),
    );
  }

  Widget _fact(BuildContext context, String title, String text) => text.isEmpty
      ? const SizedBox.shrink()
      : _Fact(title, child: Text(text, style: context.text.item));

  Widget _priorities(
    BuildContext context,
    AppLocalizations l10n,
    CourseRules rules,
  ) => _Fact(
    l10n.coursePriorities,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: NumerSpace.xs,
      children: [
        for (final (index, who) in rules.priorities.indexed)
          if (who.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: NumerSpace.xl,
                  child: Text('${index + 1}', style: context.text.itemStrong),
                ),
                Expanded(child: Text(who, style: context.text.item)),
              ],
            ),
      ],
    ),
  );
}

class _Fact extends StatelessWidget {
  const _Fact(this.title, {required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: NumerSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: NumerSpace.xs,
      children: [
        Text(title, style: context.text.label),
        child,
      ],
    ),
  );
}
