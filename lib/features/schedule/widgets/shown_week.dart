import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'data/class_plan.dart';
import 'data/class_timetable.dart';
import 'widgets/class_colors.dart';
import 'widgets/class_texts.dart';
import 'widgets/day_classes.dart';
import 'widgets/day_head.dart';
import 'widgets/side_switcher.dart';
import 'widgets/week_grid.dart';

const _hourHeight = 72.0;
const _past = -1;

DateTime mondayOf(DateTime day) =>
    day.subtract(Duration(days: day.weekday - 1));

// one term with the plan laid over it, dates stay inside the term
class ShownTerm {
  const ShownTerm({
    required this.timetable,
    required this.term,
    required this.plan,
  });

  final ClassTimetable timetable;
  final ClassTerm term;
  final ClassPlan plan;

  DateTime get first => mondayOf(term.from);
  DateTime get last => timetable.lastDayOf(term);

  DateTime clamp(DateTime day) => day.isBefore(first)
      ? first
      : day.isAfter(last)
      ? last
      : day;

  ClassDayKind kindOf(DateTime day) => timetable.kindOf(term, day);

  // the timetable names the days of a break too
  List<ClassHour> hoursOn(DateTime day) =>
      kindOf(day) == ClassDayKind.classes ? plan.on(day) : const [];
}

typedef CampusNow = ({DateTime day, int minute});

class DayView extends StatelessWidget {
  const DayView({
    super.key,
    required this.shown,
    required this.day,
    required this.now,
    required this.isForward,
    required this.onDay,
    required this.onOpen,
  });

  final ShownTerm shown;
  final DateTime day;
  final CampusNow now;
  final bool isForward;
  final ValueChanged<DateTime> onDay;
  final ValueChanged<ClassHour> onOpen;

  int get _minute => day == now.day
      ? now.minute
      : day.isBefore(now.day)
      ? 24 * 60
      : _past;

  void _turn(int days) => onDay(day.add(Duration(days: days)));

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SideSwipe(
        onTurn: (step) => _turn(step * 7),
        child: SideSwitcher(
          shown: mondayOf(day),
          isForward: isForward,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: NumerSpace.sm,
              vertical: NumerSpace.sm,
            ),
            child: Row(
              children: [
                for (var index = 0; index < 7; index++)
                  Expanded(
                    child: _head(mondayOf(day).add(Duration(days: index))),
                  ),
              ],
            ),
          ),
        ),
      ),
      Expanded(
        child: SideSwipe(
          onTurn: _turn,
          child: Align(
            alignment: Alignment.topCenter,
            child: SideSwitcher(
              shown: day,
              isForward: isForward,
              child: _classes(context),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _head(DateTime date) => DayHead(
    day: date,
    isMarked: date == day,
    isQuiet: shown.hoursOn(date).isEmpty,
    onTap: () => onDay(date),
  );

  Widget _classes(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hours = shown.hoursOn(day);
    if (hours.isEmpty) {
      return ScheduleNote(
        shown.kindOf(day) == ClassDayKind.exams
            ? l10n.scheduleExams
            : l10n.scheduleNoClasses,
      );
    }
    return DayClasses(hours: hours, minute: _minute, onOpen: onOpen);
  }
}

class WeekView extends StatelessWidget {
  const WeekView({
    super.key,
    required this.shown,
    required this.day,
    required this.now,
    required this.isForward,
    required this.onWeek,
    required this.onDay,
    required this.onOpen,
  });

  final ShownTerm shown;
  final DateTime day;
  final CampusNow now;
  final bool isForward;
  final ValueChanged<int> onWeek;
  final ValueChanged<DateTime> onDay;
  final ValueChanged<ClassHour> onOpen;

  @override
  Widget build(BuildContext context) => SideSwipe(
    onTurn: onWeek,
    child: SideSwitcher(
      shown: mondayOf(day),
      isForward: isForward,
      child: _week(context, mondayOf(day)),
    ),
  );

  Widget _week(BuildContext context, DateTime monday) {
    final l10n = AppLocalizations.of(context)!;
    // the grid keeps its size from week to week
    final meets = [
      for (final planned in shown.plan.classes) ...planned.section.meets,
    ];
    final days = daysOf(meets);
    final dates = [
      for (var index = 0; index < days; index++)
        monday.add(Duration(days: index)),
    ];
    final isEmpty = dates.every((date) => shown.hoursOn(date).isEmpty);
    final isExams = dates.any((d) => shown.kindOf(d) == ClassDayKind.exams);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NumerSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: weekGutter,
              top: NumerSpace.sm,
              bottom: NumerSpace.md,
            ),
            child: Row(
              children: [
                for (final date in dates)
                  Expanded(
                    child: DayHead(
                      day: date,
                      isMarked: date == now.day,
                      isQuiet: shown.hoursOn(date).isEmpty,
                      onTap: () => onDay(date),
                    ),
                  ),
              ],
            ),
          ),
          if (isEmpty)
            ScheduleNote(isExams ? l10n.scheduleExams : l10n.scheduleNoClasses)
          else
            WeekGrid(
              days: days,
              hours: hoursOf(meets),
              hourHeight: _hourHeight,
              now: mondayOf(now.day) == monday
                  ? (weekday: now.day.weekday, minute: now.minute)
                  : null,
              blocks: [
                for (final date in dates)
                  for (final hour in shown.hoursOn(date))
                    _block(context, l10n, date, hour),
              ],
            ),
        ],
      ),
    );
  }

  WeekBlock _block(
    BuildContext context,
    AppLocalizations l10n,
    DateTime date,
    ClassHour hour,
  ) {
    final (:planned, :meet) = hour;
    final room = roomText(l10n, meet.room);
    return WeekBlock(
      key: (planned.course.code, planned.part.kind, date, meet.from),
      meet: meet,
      title: shortCode(planned.course.code),
      label: room,
      fill: ClassColor(context, planned.color).tint,
      isDimmed:
          date.isBefore(now.day) || date == now.day && meet.to <= now.minute,
      semantics: [
        planned.course.code,
        kindText(l10n, planned.part.kind),
        dayLong(context, date),
        spanText(l10n, meet),
        room,
      ].join(', '),
      onTap: () => onOpen(hour),
    );
  }
}

class ScheduleNote extends StatelessWidget {
  const ScheduleNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: scheduleSide,
      vertical: NumerSpace.xxxl * 2,
    ),
    child: Text(text, textAlign: TextAlign.center, style: context.text.heading),
  );
}
