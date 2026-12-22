import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/class_changes.dart';
import '../data/class_plan.dart';
import 'class_texts.dart';
import 'old_timetable.dart';
import 'schedule_line.dart';
import 'shown_week.dart';

// what the student should know before the week itself
class ScheduleNotices extends StatelessWidget {
  const ScheduleNotices({
    super.key,
    required this.shown,
    required this.changes,
    required this.oldFrom,
    required this.onChooseAgain,
    required this.onChanges,
  });

  final ShownTerm shown;
  final List<ClassChange> changes;
  final DateTime? oldFrom;
  final VoidCallback? onChooseAgain;
  final ValueChanged<List<ClassChange>> onChanges;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = Theme.of(context).colorScheme.primary;
    final lost = shown.plan.lost;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (lost.isNotEmpty)
          ScheduleLine(
            text: onChooseAgain == null
                ? l10n.scheduleLost(lost.join(', '))
                : l10n.scheduleChooseAgain(lost.join(', ')),
            color: color,
            onTap: onChooseAgain,
          ),
        if (changes.isNotEmpty)
          ScheduleLine(
            text: l10n.scheduleChanged(
              {for (final one in changes) one.planned.course.code}.join(', '),
            ),
            color: color,
            onTap: () => onChanges(changes),
          ),
        if (oldFrom case final day?) OldTimetable(day),
      ],
    );
  }
}

// chosen classes the registrar names no hours for
class TimelessClasses extends StatelessWidget {
  const TimelessClasses({super.key, required this.shown, required this.onOpen});

  final ShownTerm shown;
  final ValueChanged<PlannedClass> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final planned in shown.plan.classes)
          if (planned.section.meets.isEmpty)
            ScheduleLine(
              text: [
                planned.course.code,
                kindText(l10n, planned.part.kind),
                l10n.scheduleNoTime,
              ].join(', '),
              onTap: () => onOpen(planned),
            ),
        SizedBox(height: MediaQuery.paddingOf(context).bottom + NumerSpace.xl),
      ],
    );
  }
}
