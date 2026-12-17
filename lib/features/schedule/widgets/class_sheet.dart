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
}) async =>
    await showNumerCappedSheet<bool>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => NumerSheetFrame(
        child: ClassSheet(planned: planned, rules: rules),
      ),
    ) ??
    false;

class ClassSheet extends StatelessWidget {
  const ClassSheet({super.key, required this.planned, required this.rules});

  final PlannedClass planned;
  final CourseRules? rules;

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
          Padding(
            padding: const EdgeInsets.only(bottom: NumerSpace.md),
            child: Column(
              children: [
                Text(
                  '${line.days} ${spanText(l10n, line.meet)}',
                  textAlign: TextAlign.center,
                  style: context.text.heading,
                ),
                Text(
                  roomText(l10n, line.meet.room),
                  textAlign: TextAlign.center,
                  style: context.text.label,
                ),
              ],
            ),
          ),
        if (section.meets.isEmpty)
          Text(
            l10n.scheduleNoTime,
            textAlign: TextAlign.center,
            style: context.text.heading,
          ),
        const SizedBox(height: NumerSpace.sm),
        Text(
          [
            kindText(l10n, planned.part.kind),
            l10n.scheduleSection(section.id),
            if (section.teachers.isNotEmpty) section.teachers,
          ].join(', '),
          textAlign: TextAlign.center,
          style: context.text.item,
        ),
        CourseFacts(course: planned.course, rules: rules, hasSeats: false),
      ],
    );
  }
}
