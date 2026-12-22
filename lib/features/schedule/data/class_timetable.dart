import 'dart:convert';

import 'package:flutter/foundation.dart';

const onlineRoom = 'online';
const _examSeason = Duration(days: 28);

// one hour of a week, on its weekday between its first and last date
@immutable
class ClassMeet {
  const ClassMeet({
    required this.weekday,
    required this.from,
    required this.to,
    required this.room,
    required this.first,
    required this.last,
  });

  factory ClassMeet.fromJson(List<dynamic> json, DateTime from, DateTime to) =>
      ClassMeet(
        weekday: json[0] as int,
        from: json[1] as int,
        to: json[2] as int,
        room: json[3] as String,
        first: json.length > 4 ? _date(json[4]) : from,
        last: json.length > 5 ? _date(json[5]) : to,
      );

  final int weekday;
  final int from;
  final int to;
  final String room;
  final DateTime first;
  final DateTime last;

  bool isOn(DateTime day) =>
      day.weekday == weekday && !day.isBefore(first) && !day.isAfter(last);

  bool overlaps(ClassMeet other) =>
      weekday == other.weekday &&
      from < other.to &&
      other.from < to &&
      !first.isAfter(other.last) &&
      !other.first.isAfter(last);

  bool isAtTimeOf(ClassMeet other) =>
      weekday == other.weekday &&
      from == other.from &&
      to == other.to &&
      first == other.first &&
      last == other.last;
}

@immutable
class ClassSection {
  const ClassSection({
    required this.id,
    required this.meets,
    this.teachers = '',
    this.taken = 0,
    this.seats = 0,
  });

  factory ClassSection.fromJson(
    List<dynamic> json,
    DateTime from,
    DateTime to,
  ) => ClassSection(
    id: json[0] as String,
    meets: [
      for (final meet in json[1] as List)
        ClassMeet.fromJson(meet as List, from, to),
    ],
    teachers: json[2] as String,
    taken: json[3] as int,
    seats: json[4] as int,
  );

  final String id;

  // empty when the registrar names no time
  final List<ClassMeet> meets;
  final String teachers;
  final int taken;
  final int seats;

  int get seatsLeft => seats > taken ? seats - taken : 0;

  // the registrar leaves some sections without numbers
  bool get hasSeats => seats > 0;

  bool get isFull => hasSeats && seatsLeft == 0;
}

// lectures, labs and the like, a student takes one section of each
@immutable
class ClassPart {
  const ClassPart({required this.kind, required this.sections});

  final String kind;
  final List<ClassSection> sections;
}

@immutable
class ClassCourse {
  const ClassCourse({
    required this.code,
    required this.title,
    required this.parts,
  });

  factory ClassCourse.fromJson(
    Map<String, dynamic> json,
    DateTime from,
    DateTime to,
  ) => ClassCourse(
    code: json['code'] as String,
    title: json['title'] as String,
    parts: [
      for (final group in json['groups'] as List)
        ClassPart(
          kind: (group as List)[0] as String,
          sections: [
            for (final section in group[1] as List)
              ClassSection.fromJson(section as List, from, to),
          ],
        ),
    ],
  );

  final String code;
  final String title;
  final List<ClassPart> parts;
}

@immutable
class ClassTerm {
  const ClassTerm({
    required this.id,
    required this.from,
    required this.to,
    required this.courses,
  });

  factory ClassTerm.fromJson(Map<String, dynamic> json) {
    final (from, to) = (_date(json['from']), _date(json['to']));
    return ClassTerm(
      id: json['id'] as String,
      from: from,
      to: to,
      courses: [
        for (final course in json['courses'] as List)
          ClassCourse.fromJson(course as Map<String, dynamic>, from, to),
      ],
    );
  }

  final String id;
  final DateTime from;
  final DateTime to;
  final List<ClassCourse> courses;

  ClassCourse? courseOf(String code) =>
      courses.where((course) => course.code == code).firstOrNull;

  // the code is mostly known by heart, so what starts with it leads
  List<ClassCourse> search(String text) {
    final words = _plain(text).split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return const [];
    final joined = words.join();
    bool startsCode(ClassCourse course) => course.code
        .split('/')
        .any((code) => _plain(code).replaceAll(' ', '').startsWith(joined));
    bool matches(ClassCourse course) {
      final all = _plain('${course.code} ${course.title}');
      return words.every(all.contains);
    }

    bool isTaught(ClassCourse course) => course.parts.any(
      (part) => part.sections.any((section) {
        final teachers = _plain(section.teachers);
        return words.every(teachers.contains);
      }),
    );

    final (first, rest) = (<ClassCourse>[], <ClassCourse>[]);
    final taught = <ClassCourse>[];
    for (final course in courses) {
      if (startsCode(course)) {
        first.add(course);
      } else if (matches(course)) {
        rest.add(course);
      } else if (isTaught(course)) {
        taught.add(course);
      }
    }
    return [...first, ...rest, ...taught];
  }
}

enum ClassDayKind { classes, exams, off }

typedef ClassPeriod = ({DateTime from, DateTime to, bool isExams});

@immutable
class ClassTimetable {
  const ClassTimetable({
    required this.checkedAt,
    required this.terms,
    required this.periods,
  });

  static ClassTimetable parse(String source, {DateTime? checkedAt}) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    if (json['version'] != 1) {
      throw const FormatException('unknown class timetable version');
    }
    return ClassTimetable(
      checkedAt: checkedAt ?? DateTime.parse(json['madeAt'] as String),
      terms: [
        for (final term in json['terms'] as List)
          ClassTerm.fromJson(term as Map<String, dynamic>),
      ]..sort((a, b) => a.from.compareTo(b.from)),
      periods: [
        for (final period in json['periods'] as List)
          (
            from: _date((period as Map)['from']),
            to: _date(period['to']),
            isExams: period['kind'] == 'exams',
          ),
      ],
    );
  }

  final DateTime checkedAt;
  final List<ClassTerm> terms;
  final List<ClassPeriod> periods;

  ClassTerm? termOf(String? id) =>
      terms.where((term) => term.id == id).firstOrNull;

  bool hasEnded(ClassTerm term, DateTime day) => lastDayOf(term).isBefore(day);

  ClassTerm? defaultTerm(DateTime day) {
    final open = terms.where((term) => !hasEnded(term, day)).toList()
      ..sort((a, b) => a.from.compareTo(b.from));
    return open.reversed.where((term) => !term.from.isAfter(day)).firstOrNull ??
        open.firstOrNull;
  }

  // the exams after the classes belong to the term
  DateTime lastDayOf(ClassTerm term) => periods
      .where((period) => period.isExams && period.from.isAfter(term.to))
      .map((period) => period.to)
      .where((day) => day.difference(term.to) < _examSeason)
      .fold(term.to, (last, day) => day.isAfter(last) ? day : last);

  ClassDayKind kindOf(ClassTerm term, DateTime day) {
    for (final period in periods) {
      if (day.isBefore(period.from) || day.isAfter(period.to)) continue;
      return period.isExams ? ClassDayKind.exams : ClassDayKind.off;
    }
    return day.isBefore(term.from) || day.isAfter(term.to)
        ? ClassDayKind.off
        : ClassDayKind.classes;
  }
}

final _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

String _plain(String text) =>
    text.toLowerCase().replaceAll(_separators, ' ').trim();

// dates are utc midnights, so a day is always 24 hours
DateTime _date(Object? text) => DateTime.parse('${text as String}T00:00:00Z');
