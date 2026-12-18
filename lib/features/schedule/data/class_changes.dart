import 'package:flutter/foundation.dart';

import 'class_plan.dart';
import 'class_timetable.dart';

// a chosen class whose time or room is not what the student last saw
@immutable
class ClassChange {
  const ClassChange({required this.planned, required this.before});

  final PlannedClass planned;
  final List<ClassMeet> before;
}

List<ClassPick> rememberHours(
  List<ClassPick> picks,
  ClassTerm term,
  DateTime checkedAt,
) {
  final plan = ClassPlan(term, picks);
  return [
    for (final pick in picks)
      pick.withSeen(
        SeenHours(
          atMs: checkedAt.millisecondsSinceEpoch,
          meets: {
            for (final planned in plan.classes)
              if (planned.course.code == pick.code)
                planned.part.kind: [
                  for (final meet in planned.section.meets) _row(meet),
                ],
          },
        ),
      ),
  ];
}

List<ClassChange> changesOf(
  ClassPlan plan,
  ClassTerm term,
  DateTime checkedAt,
) => [
  for (final planned in plan.classes)
    if (_seenOf(plan, planned) case final seen?)
      // another device may have seen a newer timetable than this one has
      if (checkedAt.millisecondsSinceEpoch > seen.atMs)
        if (seen.meets[planned.part.kind] case final rows?)
          if (!_isSame(rows, planned.section.meets))
            ClassChange(
              planned: planned,
              before: [
                for (final row in rows)
                  ClassMeet.fromJson(row, term.from, term.to),
              ],
            ),
];

SeenHours? _seenOf(ClassPlan plan, PlannedClass planned) => plan.picks
    .where((pick) => pick.code == planned.course.code)
    .firstOrNull
    ?.seen;

List<Object> _row(ClassMeet meet) => [
  meet.weekday,
  meet.from,
  meet.to,
  meet.room,
];

bool _isSame(List<List<dynamic>> before, List<ClassMeet> now) => setEquals(
  {for (final row in before) row.join('|')},
  {for (final meet in now) _row(meet).join('|')},
);
