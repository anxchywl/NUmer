import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/class_changes.dart';
import '../data/class_plan.dart';
import '../weeks/week_builder.dart';
import 'build_week.dart';
import 'old_timetable.dart';
import 'reveal.dart';
import 'schedule_line.dart';
import 'schedule_notices.dart';
import 'shown_week.dart';
import 'week_stage.dart';

Widget scheduleNoteSliver(String text) => SliverFillRemaining(
  hasScrollBody: false,
  child: Center(child: NumerPending(child: ScheduleNote(text))),
);

List<Widget> scheduleWeekSlivers(
  BuildContext context, {
  required ShownTerm shown,
  required WeekBuilder? builder,
  required CampusNow now,
  required DateTime monday,
  required DateTime? oldFrom,
  required bool isForward,
  required ValueChanged<int> onTurn,
  required ValueChanged<PlannedClass> onOpen,
  required VoidCallback? onChooseAgain,
  required ValueChanged<List<ClassChange>> onChanges,
  required VoidCallback onAside,
}) {
  final l10n = AppLocalizations.of(context)!;
  final empty = builder != null
      ? unbuiltNote(l10n, builder)
      : shown.plan.picks.isEmpty
      ? l10n.studyNothingYet
      : null;
  return [
    SliverToBoxAdapter(
      child: Reveal(
        child: builder == null && empty == null
            ? ScheduleNotices(
                shown: shown,
                changes: changesOf(
                  shown.plan,
                  shown.term,
                  shown.timetable.checkedAt,
                ),
                oldFrom: oldFrom,
                onChooseAgain: onChooseAgain,
                onChanges: onChanges,
              )
            : null,
      ),
    ),
    SliverToBoxAdapter(
      child: Reveal(
        child: builder != null && empty == null
            ? BuildTop(builder: builder)
            : null,
      ),
    ),
    if (empty != null)
      scheduleNoteSliver(empty)
    else ...[
      SliverToBoxAdapter(
        child: WeekStage(
          week: builder != null
              ? builtWeek(context, builder)
              : shownWeek(
                  context,
                  shown: shown,
                  monday: monday,
                  now: now,
                  onOpen: (hour) => onOpen(hour.planned),
                ),
          monday: monday,
          now: now,
          hasDates: builder == null,
          isForward: isForward,
          onTurn: builder == null
              ? onTurn
              : builder.part == null
              ? builder.turn
              : (_) {},
          onAside: builder?.part == null ? null : onAside,
        ),
      ),
      if (builder != null && oldFrom != null)
        SliverToBoxAdapter(child: OldTimetable(oldFrom)),
    ],
    SliverToBoxAdapter(
      child: Reveal(
        child: builder == null && empty == null
            ? TimelessClasses(shown: shown, onOpen: onOpen)
            : null,
      ),
    ),
  ];
}

Widget scheduleLoadSliver(AppLocalizations l10n, {VoidCallback? onRetry}) =>
    onRetry == null
    ? const SliverToBoxAdapter(
        child: NumerPending(child: NumerSkeleton(rows: 6)),
      )
    : SliverFillRemaining(
        hasScrollBody: false,
        child: NumerErrorState(
          message: l10n.scheduleLoadError,
          retryLabel: l10n.retry,
          onRetry: onRetry,
        ),
      );
