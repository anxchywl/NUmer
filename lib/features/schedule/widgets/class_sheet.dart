import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/class_plan.dart';
import '../data/course_rules.dart';
import 'class_texts.dart';
import 'course_facts.dart';

// true when its time is to be changed
Future<bool> showClassSheet(
  BuildContext context, {
  required PlannedClass planned,
  required CourseRules? rules,
  bool canChange = true,
}) async =>
    await showNumerCappedSheet<bool>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => NumerSheetFrame(
        child: ClassSheet(planned: planned, rules: rules, canChange: canChange),
      ),
    ) ??
    false;

class ClassSheet extends StatelessWidget {
  const ClassSheet({
    super.key,
    required this.planned,
    required this.rules,
    required this.canChange,
  });

  final PlannedClass planned;
  final CourseRules? rules;
  final bool canChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final section = planned.section;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumerSheetBar(
          title: planned.course.code,
          hasBack: false,
          actions: [
            if (canChange)
              NumerSheetBarAction(
                icon: Icons.edit_outlined,
                tooltip: l10n.classChange,
                onPressed: () => Navigator.of(context).pop(true),
              ),
          ],
        ),
        Text(
          planned.course.title,
          textAlign: TextAlign.center,
          style: context.text.label,
        ),
        const SizedBox(height: NumerSpace.xl),
        for (final line in meetLines(context, section.meets))
          FactRow(
            '${line.days} ${spanText(l10n, line.meet)}',
            end: roomText(l10n, line.meet.room),
          ),
        if (section.meets.isEmpty) FactRow(l10n.scheduleNoTime),
        FactRow(
          '${kindText(l10n, planned.part.kind)} ${section.id}',
          end: section.teachers,
        ),
        CourseFacts(course: planned.course, rules: rules, hasSeats: false),
      ],
    );
  }
}
