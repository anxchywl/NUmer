import 'package:flutter/widgets.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/class_plans.dart';
import '../data/class_timetable.dart';
import 'plan_sheet.dart';
import 'schedule_options.dart';
import 'shown_week.dart';

// asks for the name and the semester, null when nothing was added
Future<({ClassTerm term, String id})?> addPlan(
  BuildContext context, {
  required ClassPlanStore plans,
  required ShownTerm shown,
  required List<ClassTerm> terms,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final answer = await showPlanSheet(
    context,
    terms: terms,
    term: shown.term,
    name: '',
    hintOf: (term) => unnamedPlanText(l10n, term, plans.idsOf(term.id).length),
    isNew: true,
  );
  if (!context.mounted || answer == null) return null;
  final term = answer.term;
  final id = await plans.add(
    term.id,
    // another semester has other classes
    term.id == shown.term.id ? shown.plan.picks : const [],
    name: answer.name,
  );
  return id == null ? null : (term: term, id: id);
}

// a new name, or away with it, which onDelete hears before it happens
Future<void> changePlan(
  BuildContext context, {
  required ClassPlanStore plans,
  required SemesterPlan plan,
  required VoidCallback onDelete,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final answer = await showPlanSheet(
    context,
    terms: const [],
    term: plan.term,
    name: plan.name,
    hintOf: (term) => unnamedPlanText(l10n, term, plan.place),
    canDelete: plans.idsOf(plan.term.id).contains(plan.id),
  );
  if (!context.mounted || answer == null) return;
  if (!answer.isDeleted) return plans.rename(plan.id, answer.name);
  onDelete();
  await plans.remove(plan.term.id, plan.id);
}
