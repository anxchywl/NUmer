import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/word_line.dart';

import '../data/class_plans.dart';
import '../data/class_timetable.dart';
import 'class_texts.dart';

// a week of a semester, a semester can have any number of them
typedef SemesterPlan = ({ClassTerm term, String id, int place});

List<SemesterPlan> semesterPlans(
  ClassTimetable timetable,
  ClassPlanStore plans,
) {
  // a semester without a week still has its place in the line
  List<String> idsOf(ClassTerm term) {
    final ids = plans.idsOf(term.id);
    return ids.isEmpty ? [term.id] : ids;
  }

  return [
    for (final term in timetable.terms)
      for (final (place, id) in idsOf(term).indexed)
        (term: term, id: id, place: place),
  ];
}

String semesterPlanText(AppLocalizations l10n, SemesterPlan plan) {
  final name = semesterText(l10n, plan.term, short: true);
  return plan.place == 0 ? name : '$name (${plan.place + 1})';
}

class ScheduleOptions extends StatelessWidget {
  const ScheduleOptions({
    super.key,
    required this.plans,
    required this.selected,
    required this.onSelect,
    required this.onAdd,
    required this.onDelete,
  });

  final List<SemesterPlan> plans;
  final String? selected;
  final ValueChanged<SemesterPlan> onSelect;
  final VoidCallback? onAdd;
  final ValueChanged<SemesterPlan> onDelete;

  // the last week of a semester stays
  bool _canDelete(SemesterPlan plan) =>
      plans.where((one) => one.term.id == plan.term.id).length > 1;

  Future<void> _delete(BuildContext context, SemesterPlan plan) async {
    if (!_canDelete(plan)) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showNumerConfirm(
      context,
      title: l10n.scheduleDeletePlan(semesterPlanText(l10n, plan)),
      confirmLabel: l10n.delete,
      destructive: true,
    );
    if (context.mounted && confirmed) onDelete(plan);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return WordLine(
      values: plans,
      labelOf: (plan) => semesterPlanText(l10n, plan),
      selected: plans.where((plan) => plan.id == selected).firstOrNull,
      onSelect: onSelect,
      onHold: (plan) => unawaited(_delete(context, plan)),
      trailing: onAdd == null
          ? null
          : NumerIconAction(
              icon: const Icon(Icons.add_rounded),
              tooltip: l10n.scheduleAddPlan,
              onPressed: onAdd!,
            ),
    );
  }
}
