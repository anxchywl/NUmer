import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'class_timetable.dart';

// the hours of the chosen sections as the student last saw them
@immutable
class SeenHours {
  const SeenHours({required this.atMs, required this.meets});

  factory SeenHours.fromJson(Map<String, dynamic> json) => SeenHours(
    atMs: json['at'] as int,
    meets: {
      for (final MapEntry(:key, :value) in (json['meets'] as Map).entries)
        key as String: [for (final row in value as List) row as List<dynamic>],
    },
  );

  // the check of the timetable they come from
  final int atMs;

  // kind of the part to weekday, start, end and room of its hours
  final Map<String, List<List<dynamic>>> meets;

  Map<String, dynamic> toJson() => {'at': atMs, 'meets': meets};
}

// one chosen course with a section for each of its parts
@immutable
class ClassPick {
  const ClassPick({
    required this.code,
    required this.color,
    required this.sections,
    this.seen,
  });

  final String code;

  // a place in the palette, it stays when another course goes
  final int color;

  // kind of the part to the id of its section
  final Map<String, String> sections;

  // no part of the choice, so two picks are equal without it
  final SeenHours? seen;

  ClassPick withSeen(SeenHours seen) =>
      ClassPick(code: code, color: color, sections: sections, seen: seen);

  Map<String, dynamic> toJson() => {
    'code': code,
    'color': color,
    'sections': sections,
    'seen': ?seen?.toJson(),
  };

  @override
  bool operator ==(Object other) =>
      other is ClassPick &&
      other.code == code &&
      other.color == color &&
      mapEquals(other.sections, sections);

  @override
  int get hashCode => Object.hash(code, color, sections.length);
}

String? encodePicks(List<ClassPick> picks) => picks.isEmpty
    ? null
    : jsonEncode([for (final pick in picks) pick.toJson()]);

// a week without a name of its own stays a plain list
String encodePlan(List<ClassPick> picks, String name) => name.isEmpty
    ? encodePicks(picks) ?? '[]'
    : jsonEncode({
        'name': name,
        'picks': [for (final pick in picks) pick.toJson()],
      });

String planNameIn(String? source) => switch (jsonDecode(source ?? '[]')) {
  {'name': final String name} => name,
  _ => '',
};

List<ClassPick> decodePicks(String? source) {
  if (source == null) return const [];
  final json = jsonDecode(source);
  final picks = json is Map ? json['picks'] : json;
  return [
    for (final pick in (picks as List).cast<Map<String, dynamic>>())
      ClassPick(
        code: pick['code'] as String,
        color: pick['color'] as int,
        sections: (pick['sections'] as Map).cast<String, String>(),
        seen: switch (pick['seen']) {
          final Map<String, dynamic> seen => SeenHours.fromJson(seen),
          _ => null,
        },
      ),
  ];
}

// one chosen section as the timetable of today has it
@immutable
class PlannedClass {
  const PlannedClass({
    required this.course,
    required this.part,
    required this.section,
    required this.color,
  });

  final ClassCourse course;
  final ClassPart part;
  final ClassSection section;
  final int color;
}

typedef ClassHour = ({PlannedClass planned, ClassMeet meet});

// the picks of a term laid over its timetable
class ClassPlan {
  ClassPlan(ClassTerm term, this.picks) {
    for (final pick in picks) {
      final course = term.courseOf(pick.code);
      if (course == null) {
        lost.add(pick.code);
        continue;
      }
      final kinds = {for (final part in course.parts) part.kind};
      if (!kinds.containsAll(pick.sections.keys)) lost.add(pick.code);
      for (final part in course.parts) {
        final id = pick.sections[part.kind];
        final section = part.sections.where((one) => one.id == id).firstOrNull;
        if (section == null) {
          if (!lost.contains(pick.code)) lost.add(pick.code);
          continue;
        }
        classes.add(
          PlannedClass(
            course: course,
            part: part,
            section: section,
            color: pick.color,
          ),
        );
      }
    }
  }

  final List<ClassPick> picks;
  final classes = <PlannedClass>[];

  // courses whose section the timetable no longer has
  final lost = <String>[];

  List<ClassHour> _hours(bool Function(ClassMeet meet) takes) => [
    for (final planned in classes)
      for (final meet in planned.section.meets)
        if (takes(meet)) (planned: planned, meet: meet),
  ]..sort((a, b) => a.meet.from.compareTo(b.meet.from));

  List<ClassHour> on(DateTime day) => _hours((meet) => meet.isOn(day));

  bool hasClassesOn(DateTime day) => classes.any(
    (planned) => planned.section.meets.any((meet) => meet.isOn(day)),
  );
}
