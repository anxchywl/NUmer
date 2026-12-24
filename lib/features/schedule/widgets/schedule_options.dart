import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/word_line.dart';

import '../data/class_plans.dart';
import '../data/class_timetable.dart';
import 'class_texts.dart';

// a week of a semester, a semester can have any number of them
typedef SemesterPlan = ({ClassTerm term, String id, int place, String name});

List<SemesterPlan> semesterPlans(
  ClassTimetable? timetable,
  ClassPlanStore plans,
) {
  // a semester without a week still has its place in the line
  List<String> idsOf(ClassTerm term) {
    final ids = plans.idsOf(term.id);
    return ids.isEmpty ? [term.id] : ids;
  }

  return [
    for (final term in timetable?.terms ?? const <ClassTerm>[])
      for (final (place, id) in idsOf(term).indexed)
        (term: term, id: id, place: place, name: plans.nameOf(id)),
  ];
}

String semesterPlanText(AppLocalizations l10n, SemesterPlan plan) =>
    plan.name.isEmpty
    ? unnamedPlanText(l10n, plan.term, plan.place)
    : plan.name;

String unnamedPlanText(AppLocalizations l10n, ClassTerm term, int place) {
  final semester = semesterText(l10n, term, short: true);
  return place == 0 ? semester : '$semester (${place + 1})';
}

class ScheduleOptions extends StatelessWidget {
  const ScheduleOptions({
    super.key,
    required this.plans,
    required this.selected,
    required this.onSelect,
    required this.onAdd,
    required this.onHold,
  });

  final List<SemesterPlan> plans;
  final String? selected;
  final ValueChanged<SemesterPlan> onSelect;
  final VoidCallback? onAdd;
  final ValueChanged<SemesterPlan> onHold;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return WordLine(
      values: plans,
      labelOf: (plan) => semesterPlanText(l10n, plan),
      selected: plans.where((plan) => plan.id == selected).firstOrNull,
      onSelect: onSelect,
      onHold: onHold,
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
