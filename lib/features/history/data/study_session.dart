import 'package:flutter/foundation.dart';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/storage.dart';

@immutable
class StudySession {
  const StudySession({
    required this.id,
    required this.courseId,
    required this.start,
    required this.end,
    this.note = '',
  });

  final String id;
  final String courseId;

  // local time
  final DateTime start;
  final DateTime end;
  final String note;

  int get seconds => end.difference(start).inSeconds;

  // a session over midnight belongs to the day it started on
  DateTime get day => start.startOfDay;

  @override
  bool operator ==(Object other) =>
      other is StudySession &&
      other.id == id &&
      other.courseId == courseId &&
      other.start == start &&
      other.end == end &&
      other.note == note;

  @override
  int get hashCode => Object.hash(id, courseId, start, end, note);
}

@immutable
class StudySessions {
  const StudySessions(this.list);

  // newest first
  final List<StudySession> list;

  List<SessionDay> get days {
    final days = <SessionDay>[];
    for (final session in list) {
      if (days.isEmpty || days.last.day != session.day) {
        days.add((day: session.day, sessions: []));
      }
      days.last.sessions.add(session);
    }
    return days;
  }

  // compared by value, so a read that changes nothing redraws nothing
  @override
  bool operator ==(Object other) =>
      other is StudySessions && listEquals(other.list, list);

  @override
  int get hashCode => Object.hashAll(list);
}

typedef SessionDay = ({DateTime day, List<StudySession> sessions});

int totalSeconds(Iterable<StudySession> sessions) =>
    sessions.fold(0, (total, session) => total + session.seconds);

// every filter that is left out lets all sessions through
Future<StudySessions> loadSessions({
  String? courseId,
  DateTime? from,
  DateTime? to,
  bool Function(String courseId)? includes,
}) async {
  final stored = await Storage.listSessions();
  return StudySessions([
    for (final record in stored)
      if (_session(record) case final session
          when (courseId == null || session.courseId == courseId) &&
              (includes == null || includes(session.courseId)) &&
              (from == null || session.end.isAfter(from)) &&
              (to == null || session.start.isBefore(to)))
        session,
  ]);
}

StudySession _session(Map<String, dynamic> record) => StudySession(
  id: record['id'] as String,
  courseId: record['courseId'] as String,
  start: record['startLocal'] as DateTime,
  end: record['endLocal'] as DateTime,
  note: (record['notes'] as String? ?? '').trim(),
);
