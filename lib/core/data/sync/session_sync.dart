import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/study_days.dart';
import 'package:numer_app/core/data/sync/study_sync.dart';

// co-members can read sessions, so a deleted one keeps nothing but its deletion
Map<String, dynamic> sessionToRemote(LocalSession session) {
  if (session.deleted) {
    return {
      'uid': session.uid,
      'deleted': true,
      'updatedAt': FieldValue.serverTimestamp(),
      // a merge keeps a stray field of an old layout, which the rules leave alone
      for (final key in _sessionPayloadKeys) key: FieldValue.delete(),
    };
  }
  return {
    'uid': session.uid,
    'courseId': session.courseId,
    'startUtc': Timestamp.fromMillisecondsSinceEpoch(session.startUtcMs),
    'endUtc': Timestamp.fromMillisecondsSinceEpoch(session.endUtcMs),
    'seconds': session.seconds,
    'kind': session.kind,
    'notes': session.notes,
    'createdAt': Timestamp.fromMillisecondsSinceEpoch(session.createdAtMs),
    'deleted': false,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}

const _sessionPayloadKeys = [
  'courseId',
  'startUtc',
  'endUtc',
  'seconds',
  'kind',
  'notes',
  'createdAt',
];

Future<void> applyRemoteSession(
  LocalDatabase db, {
  required String uid,
  required String id,
  required Map<String, dynamic> data,
}) async {
  final updatedAt = timestampToMs(data['updatedAt']);
  final session = db.getSessionById(id);
  final deleted = data['deleted'] == true;
  if (session == null) {
    if (deleted) return;
    await db.putSession(
      LocalSession(
        id: id,
        uid: uid,
        courseId: data['courseId'] as String? ?? '',
        startUtcMs: timestampToMs(data['startUtc']),
        endUtcMs: timestampToMs(data['endUtc']),
        seconds: (data['seconds'] as num?)?.toInt() ?? 0,
        kind: data['kind'] as String?,
        notes: data['notes'] as String?,
        createdAtMs: timestampToMs(data['createdAt']),
        updatedAtMs: updatedAt,
        dirty: false,
      ),
    );
    return;
  }

  if (!await takesRemote(db, session, 'sessions', updatedAt)) return;

  // a tombstone carries no fields, the local copy keeps them until it is removed
  if (!deleted) {
    session
      ..courseId = data['courseId'] as String? ?? session.courseId
      ..startUtcMs = timestampToMs(data['startUtc'])
      ..endUtcMs = timestampToMs(data['endUtc'])
      ..seconds = (data['seconds'] as num?)?.toInt() ?? session.seconds
      ..kind = data['kind'] as String?
      ..notes = data['notes'] as String?;
  }
  session
    ..deleted = deleted
    ..updatedAtMs = updatedAt
    ..dirty = false;
  await session.save();
}

Map<String, dynamic> goalToRemote(LocalGoal goal) {
  return {
    'uid': goal.uid,
    'hours': goal.hours,
    'deleted': goal.deleted,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}

Future<void> applyRemoteGoal(
  LocalDatabase db, {
  required String uid,
  required String id,
  required Map<String, dynamic> data,
}) async {
  final updatedAt = timestampToMs(data['updatedAt']);
  var goal = db.getGoalById(id);
  if (goal == null) {
    goal = LocalGoal(
      id: id,
      uid: uid,
      hours: (data['hours'] as num?)?.toDouble(),
      updatedAtMs: updatedAt,
      dirty: false,
      deleted: data['deleted'] == true,
    );
    await db.putGoal(goal);
  } else {
    if (!await takesRemote(db, goal, 'goals', updatedAt)) return;
    goal
      ..hours = (data['hours'] as num?)?.toDouble()
      ..deleted = data['deleted'] == true
      ..updatedAtMs = updatedAt
      ..dirty = false;
    await goal.save();
  }

  final course = db.getCourseById(id);
  if (course != null) {
    // a deleted goal keeps its last hours, the course must not show them
    course.goalHours = goal.deleted ? null : goal.hours;
    await course.save();
  }
}

// seconds already written for this run; its session ids come from the start of each part and
// the course, so no other session matches
int recordedSeconds(LocalDatabase db, String courseId, List<DayPart> parts) {
  final starts = {for (final part in parts) part.start.millisecondsSinceEpoch};
  return db
      .sessions()
      .where((s) => s.courseId == courseId && starts.contains(s.startUtcMs))
      .fold(0, (total, session) => total + session.seconds);
}

// a run cut at midnight was counted as one, so its parts give back together what it added
int minutesLostWith(LocalDatabase db, String id, DateTime start, DateTime end) {
  final own = end.difference(start).inSeconds;
  final session = db.getSessionById(id);
  if (session == null) return own ~/ 60;
  final cuts = [
    if (start == start.startOfDay) start.millisecondsSinceEpoch,
    if (end == end.startOfDay) end.millisecondsSinceEpoch,
  ];
  final rest = db
      .sessions()
      .where(
        (other) =>
            other.id != id &&
            other.courseId == session.courseId &&
            other.kind == session.kind &&
            (cuts.contains(other.startUtcMs) || cuts.contains(other.endUtcMs)),
      )
      .fold(0, (total, other) => total + other.seconds);
  return (own + rest) ~/ 60 - rest ~/ 60;
}
