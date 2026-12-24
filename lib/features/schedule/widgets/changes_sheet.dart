import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/class_changes.dart';
import '../data/class_plans.dart';
import '../data/class_timetable.dart';
import 'class_texts.dart';
import 'shown_week.dart';

// the new hours count as seen once the sheet was closed
Future<void> acknowledgeChanges(
  BuildContext context, {
  required ClassPlanStore plans,
  required String id,
  required ShownTerm shown,
  required List<ClassChange> changes,
}) async {
  await showChangesSheet(context, changes);
  if (!context.mounted || !plans.idsOf(shown.term.id).contains(id)) return;
  final picks = plans.picksOf(id);
  final checkedAt = shown.timetable.checkedAt;
  if (!listEquals(picks, shown.plan.picks) ||
      picks.any(
        (pick) => (pick.seen?.atMs ?? 0) > checkedAt.millisecondsSinceEpoch,
      )) {
    return;
  }
  await plans.save(id, rememberHours(picks, shown.term, checkedAt));
}

Future<void> showChangesSheet(
  BuildContext context,
  List<ClassChange> changes,
) => showNumerCappedSheet<void>(
  context: context,
  useRootNavigator: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => NumerSheetFrame(child: ChangesSheet(changes)),
);

class ChangesSheet extends StatelessWidget {
  const ChangesSheet(this.changes, {super.key});

  final List<ClassChange> changes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumerSheetBar(title: l10n.scheduleChanges, hasBack: false),
        for (final change in changes) ...[
          const SizedBox(height: NumerSpace.lg),
          _Change(change),
        ],
        const SizedBox(height: NumerSpace.lg),
      ],
    );
  }
}

class _Change extends StatelessWidget {
  const _Change(this.change);

  final ClassChange change;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ClassChange(:planned, :before) = change;
    return Column(
      children: [
        Text(
          '${planned.course.code}, ${kindText(l10n, planned.part.kind)}',
          textAlign: TextAlign.center,
          style: context.text.item,
        ),
        const SizedBox(height: NumerSpace.xs),
        for (final line in _lines(context, l10n, before))
          Text(
            line,
            semanticsLabel: l10n.scheduleBefore(line),
            textAlign: TextAlign.center,
            style: context.text.label.copyWith(
              decoration: TextDecoration.lineThrough,
            ),
          ),
        const SizedBox(height: NumerSpace.xs),
        for (final line in _lines(context, l10n, planned.section.meets))
          Text(line, textAlign: TextAlign.center, style: context.text.heading),
      ],
    );
  }

  List<String> _lines(
    BuildContext context,
    AppLocalizations l10n,
    List<ClassMeet> meets,
  ) => meets.isEmpty
      ? [l10n.scheduleNoTime]
      : [
          for (final line in meetLines(context, meets))
            [
              '${line.days} ${spanText(l10n, line.meet)}',
              if (line.meet.room.isNotEmpty) roomText(l10n, line.meet.room),
            ].join(', '),
        ];
}
