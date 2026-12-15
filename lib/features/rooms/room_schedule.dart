import 'dart:convert';

import 'package:flutter/foundation.dart';

// a break between two classes is no quiet time
const _pause = 15;

typedef MinuteSpan = ({int from, int to});

@immutable
class RoomLesson {
  const RoomLesson({
    required this.weekday,
    required this.from,
    required this.to,
    required this.first,
    required this.last,
  });

  factory RoomLesson.fromJson(List<dynamic> json) => RoomLesson(
    weekday: json[0] as int,
    from: json[1] as int,
    to: json[2] as int,
    first: _date(json[3]),
    last: _date(json[4]),
  );

  final int weekday;
  final int from;
  final int to;
  final DateTime first;
  final DateTime last;

  bool isOn(DateTime day) =>
      day.weekday == weekday && !day.isBefore(first) && !day.isAfter(last);
}

@immutable
class CampusRoom {
  const CampusRoom({
    required this.name,
    required this.block,
    required this.seats,
    required this.isOnPortal,
    required this.lessons,
    bool? isTracked,
  }) : isTracked = isTracked ?? lessons.length > 0;

  factory CampusRoom.fromJson(Map<String, dynamic> json) => CampusRoom(
    name: json['name'] as String,
    block: json['block'] as String,
    seats: json['seats'] as int,
    isOnPortal: json['portal'] as bool,
    lessons: [
      for (final lesson in json['lessons'] as List)
        RoomLesson.fromJson(lesson as List),
    ],
  );

  final String name;
  final String block;

  // zero when nobody told
  final int seats;
  final bool isOnPortal;
  final List<RoomLesson> lessons;

  // a room only the portal knows has no classes to go by
  final bool isTracked;

  CampusRoom get withoutLessons => CampusRoom(
    name: name,
    block: block,
    seats: seats,
    isOnPortal: isOnPortal,
    lessons: const [],
    isTracked: isTracked,
  );

  // without the block, which stands above the list
  String get shortName {
    for (final prefix in ['($block) ', '$block ']) {
      if (name.startsWith(prefix)) return name.substring(prefix.length);
    }
    return name;
  }

  // classes of one day in order, those that follow each other joined
  List<MinuteSpan> busyOn(DateTime day) {
    final today = [
      for (final lesson in lessons)
        if (lesson.isOn(day)) (from: lesson.from, to: lesson.to),
    ]..sort((a, b) => a.from.compareTo(b.from));
    final joined = <MinuteSpan>[];
    for (final span in today) {
      if (joined.isEmpty || span.from - joined.last.to > _pause) {
        joined.add(span);
      } else if (span.to > joined.last.to) {
        joined.last = (from: joined.last.from, to: span.to);
      }
    }
    return joined;
  }
}

@immutable
class RoomTerm {
  const RoomTerm({required this.from, required this.to, required this.rooms});

  factory RoomTerm.fromJson(Map<String, dynamic> json) => RoomTerm(
    from: _date(json['from']),
    to: _date(json['to']),
    rooms: [
      for (final room in json['rooms'] as List)
        CampusRoom.fromJson(room as Map<String, dynamic>),
    ],
  );

  final DateTime from;
  final DateTime to;
  final List<CampusRoom> rooms;

  bool contains(DateTime day) => !day.isBefore(from) && !day.isAfter(to);
}

typedef RoomPeriod = ({DateTime from, DateTime to, bool isExams});

enum CampusDayKind { classes, exams, off }

@immutable
class RoomSchedule {
  const RoomSchedule({
    required this.checkedAt,
    required this.terms,
    required this.periods,
  });

  static RoomSchedule parse(String source, {DateTime? checkedAt}) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    if (json['version'] != 1) {
      throw const FormatException('unknown room schedule version');
    }
    return RoomSchedule(
      checkedAt: checkedAt ?? DateTime.parse(json['madeAt'] as String),
      terms: [
        for (final term in json['terms'] as List)
          RoomTerm.fromJson(term as Map<String, dynamic>),
      ],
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
  final List<RoomTerm> terms;
  final List<RoomPeriod> periods;

  RoomTerm? termOn(DateTime day) =>
      terms.where((term) => term.contains(day)).firstOrNull;

  CampusDayKind kindOf(DateTime day) {
    for (final period in periods) {
      if (day.isBefore(period.from) || day.isAfter(period.to)) continue;
      return period.isExams ? CampusDayKind.exams : CampusDayKind.off;
    }
    return termOn(day) == null ? CampusDayKind.off : CampusDayKind.classes;
  }

  DateTime? get lastDay => terms.lastOrNull?.to;

  // that day itself when it has classes
  DateTime? nextClassDay(DateTime day) {
    final last = lastDay;
    if (last == null) return null;
    for (
      var next = day;
      !next.isAfter(last);
      next = next.add(const Duration(days: 1))
    ) {
      if (kindOf(next) == CampusDayKind.classes) return next;
    }
    return null;
  }

  // the blocks of the term shown, by number and the halls last
  static List<String> blocksOf(RoomTerm term) {
    final blocks = {for (final room in term.rooms) room.block}.toList();
    int rank(String block) => switch (int.tryParse(block[0])) {
      final number? => number,
      null when block == hallBlock => 20,
      null => 10,
    };
    return blocks..sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0 ? byRank : a.compareTo(b);
    });
  }

  static const hallBlock = 'halls';
}

// dates are utc midnights, so a day is always 24 hours
DateTime _date(Object? text) => DateTime.parse('${text as String}T00:00:00Z');
