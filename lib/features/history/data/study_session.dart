import 'package:flutter/foundation.dart';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/storage/storage.dart';

@immutable
class StudySession {
  const StudySession({
    required this.id,
    required this.courseId,
    required this.start,
    required this.end,
  });

  final String id;
  final String courseId;

  // local time
  final DateTime start;
  final DateTime end;

  int get seconds => end.difference(start).inSeconds;

  // a session over midnight belongs to the day it started on
  DateTime get day => start.startOfDay;

  @override
  bool operator ==(Object other) =>
      other is StudySession &&
      other.id == id &&
      other.courseId == courseId &&
      other.start == start &&
      other.end == end;

  @override
  int get hashCode => Object.hash(id, courseId, start, end);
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

// all of them without the filter
Future<StudySessions> loadSessions({
  bool Function(String courseId)? includes,
}) async {
  final stored = await Storage.listSessions();
  return StudySessions([
    for (final record in stored)
      if (_session(record) case final session
          when includes == null || includes(session.courseId))
        session,
  ]);
}

StudySession _session(Map<String, dynamic> record) => StudySession(
  id: record['id'] as String,
  courseId: record['courseId'] as String,
  start: record['startLocal'] as DateTime,
  end: record['endLocal'] as DateTime,
);
