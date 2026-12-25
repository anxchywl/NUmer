import 'package:flutter/material.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/class_plan.dart';
import '../data/class_timetable.dart';
import 'class_colors.dart';
import 'class_texts.dart';
import 'week_block.dart';
import 'week_grid.dart';
import 'week_stage.dart';

const _hourHeight = 72.0;

DateTime mondayOf(DateTime day) =>
    day.subtract(Duration(days: day.weekday - 1));

// one term with the plan laid over it, weeks stay inside the term
class ShownTerm {
  ShownTerm({
    required this.timetable,
    required this.term,
    required this.plan,
    this.isPast = false,
  });

  final ClassTimetable timetable;
  final ClassTerm term;
  final ClassPlan plan;
  final bool isPast;

  ShownTerm withPicks(List<ClassPick> picks) => ShownTerm(
    timetable: timetable,
    term: term,
    plan: ClassPlan(term, picks),
    isPast: isPast,
  );

  late final _meets = [
    for (final planned in plan.classes) ...planned.section.meets,
  ];

  // the grid keeps its size from week to week
  late final int days = daysOf(_meets);
  late final hours = hoursOf(_meets);

  DateTime get _first => mondayOf(term.from);
  DateTime get _last => mondayOf(isPast ? term.to : timetable.lastDayOf(term));

  // on a weekend without classes the next week matters
  DateTime weekOf(DateTime day) => isPast
      ? _last
      : clamp(mondayOf(day.weekday > days ? day.add(_weekend) : day));

  DateTime clamp(DateTime monday) => monday.isBefore(_first)
      ? _first
      : monday.isAfter(_last)
      ? _last
      : monday;

  ClassDayKind kindOf(DateTime day) => timetable.kindOf(term, day);

  // the timetable names the days of a break too
  List<ClassHour> hoursOn(DateTime day) =>
      kindOf(day) == ClassDayKind.classes ? plan.on(day) : const [];
}

const _weekend = Duration(days: 2);

StagedWeek shownWeek(
  BuildContext context, {
  required ShownTerm shown,
  required DateTime monday,
  required CampusNow now,
  required ValueChanged<ClassHour> onOpen,
}) {
  final l10n = AppLocalizations.of(context)!;
  final dates = [
    for (var index = 0; index < shown.days; index++)
      monday.add(Duration(days: index)),
  ];
  final isExams = dates.any((d) => shown.kindOf(d) == ClassDayKind.exams);
  final busy = {
    for (final date in dates)
      if (shown.hoursOn(date).isNotEmpty) date.weekday,
  };
  return StagedWeek(
    days: shown.days,
    hours: shown.hours,
    hourHeight: _hourHeight,
    busyDays: busy,
    note: busy.isNotEmpty
        ? null
        : isExams
        ? l10n.scheduleExams
        : l10n.scheduleNoClasses,
    blocks: [
      for (final date in dates)
        for (final hour in shown.hoursOn(date))
          _block(
            context,
            l10n,
            date: date,
            hour: hour,
            isPast:
                date.isBefore(now.day) ||
                date == now.day && hour.meet.to <= now.minute,
            onOpen: onOpen,
          ),
    ],
  );
}

WeekBlock _block(
  BuildContext context,
  AppLocalizations l10n, {
  required DateTime date,
  required ClassHour hour,
  required bool isPast,
  required ValueChanged<ClassHour> onOpen,
}) {
  final (:planned, :meet) = hour;
  final (code, kind) = (planned.course.code, planned.part.kind);
  final room = roomText(l10n, meet.room);
  return WeekBlock(
    key: blockKey(code, kind, planned.section.meets.indexOf(meet)),
    meet: meet,
    title: shortCode(code),
    label: room,
    fill: ClassColor(context, planned.color).tint,
    isDimmed: isPast,
    semantics: [
      code,
      kindText(l10n, kind),
      dayLong(context, date),
      spanText(l10n, meet),
      room,
    ].join(', '),
    onTap: () => onOpen(hour),
  );
}
