import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/storage/storage.dart';

import '../models/group_statistics.dart';
import 'unlisted_member.dart';

const _patience = Duration(seconds: 15);

// a cached answer would pass for the news of the server
const _fromServer = GetOptions(source: Source.server);

// the sessions and courses of another member, copied to the phone for the pop-up
class MemberStudy {
  const MemberStudy(this._firestore);

  final FirebaseFirestore _firestore;

  Future<MemberSubjectStats> read(String uid, StatisticsPeriod period) async =>
      memberSubjects(
        await Storage.getPeerSessions(uid),
        await Storage.getPeerCourses(uid),
        period,
        DateTime.now(),
      );

  Future<void> pull(String uid, StatisticsPeriod period) =>
      Future.wait([_pullSessions(uid, period), _pullCourses(uid)]);

  Future<QuerySnapshot<Map<String, dynamic>>> _changedSince(
    String uid,
    String collection,
    DateTime since,
  ) => _firestore
      .collection('users')
      .doc(uid)
      .collection(collection)
      .where('updatedAt', isGreaterThan: since)
      .get(_fromServer)
      .timeout(_patience);

  // a session of the period was last written in it or later, the clock of a phone can be ahead
  Future<void> _pullSessions(String uid, StatisticsPeriod period) async {
    final snapshot = await _changedSince(
      uid,
      'sessions',
      period.getDateRange().$1.toUtc().subtract(const Duration(hours: 1)),
    );
    var newest = await Storage.getLastPeerSync(uid);
    for (final doc in snapshot.docs) {
      final session = _sessionFrom(uid, doc);
      if (session.updatedAtMs > newest) newest = session.updatedAtMs;
      await Storage.putPeerSession(session);
    }
    if (snapshot.docs.isNotEmpty) await Storage.setLastPeerSync(uid, newest);
  }

  Future<void> _pullCourses(String uid) async {
    var newest = await Storage.getLastPeerCourseSync(uid);
    final snapshot = await _changedSince(
      uid,
      'courses',
      DateTime.fromMillisecondsSinceEpoch(newest),
    );
    for (final doc in snapshot.docs) {
      final course = _courseFrom(uid, doc);
      if (course.updatedAtMs > newest) newest = course.updatedAtMs;
      await Storage.putPeerCourse(course);
    }
    if (snapshot.docs.isNotEmpty) {
      await Storage.setLastPeerCourseSync(uid, newest);
    }
  }
}

int _millis(Object? time) => (time as Timestamp?)?.millisecondsSinceEpoch ?? 0;

LocalSession _sessionFrom(
  String uid,
  QueryDocumentSnapshot<Map<String, dynamic>> doc,
) {
  final data = doc.data();
  return LocalSession(
    id: doc.id,
    uid: uid,
    courseId: data['courseId'] as String? ?? 'unknown',
    startUtcMs: _millis(data['startUtc'] ?? data['start']),
    endUtcMs: _millis(data['endUtc'] ?? data['end']),
    seconds: (data['seconds'] as num?)?.toInt() ?? 0,
    kind: data['kind'] as String?,
    notes: data['notes'] as String?,
    createdAtMs: _millis(data['createdAt']),
    updatedAtMs: _millis(data['updatedAt']),
    dirty: false,
    deleted: data['deleted'] == true,
  );
}

LocalCourse _courseFrom(
  String uid,
  QueryDocumentSnapshot<Map<String, dynamic>> doc,
) {
  final data = doc.data();
  return LocalCourse(
    id: doc.id,
    uid: uid,
    updatedAtMs: _millis(data['updatedAt']),
    name: data['name'] as String? ?? 'Unnamed Course',
    day: data['day'] as String? ?? '',
    start: _clockTime(data['start']),
    end: _clockTime(data['end']),
    colorValue: (data['colorValue'] as num?)?.toInt() ?? 0xFF9CA3AF,
    credits: (data['credits'] as num?)?.toDouble(),
    expLevel: (data['expLevel'] as num?)?.toInt() ?? 1,
    goalHours: (data['goalHours'] as num?)?.toDouble(),
    totalMinutes: (data['totalMinutes'] as num?)?.toInt() ?? 0,
    pomodoroLongBreakMinutes: (data['pomodoroLongBreakMinutes'] as num?)
        ?.toInt(),
    sortOrder: (data['sortOrder'] as num?)?.toInt(),
    hiddenFromLeaderboard: data['hiddenFromLeaderboard'] == true,
    dirty: false,
    deleted: data['deleted'] == true,
  );
}

String _clockTime(Object? time) {
  if (time is! Map) return time as String? ?? '';
  String two(Object? value) =>
      '${(value as num?)?.toInt() ?? 0}'.padLeft(2, '0');
  return '${two(time['hour'])}:${two(time['minute'])}';
}

// a session belongs to the day it started, as on the board
MemberSubjectStats memberSubjects(
  Iterable<LocalSession> sessions,
  Iterable<LocalCourse> courses,
  StatisticsPeriod period,
  DateTime now,
) {
  final shown = {
    for (final course in courses)
      if (!course.hiddenFromLeaderboard) course.id: course,
  };
  final subjects = <String, SubjectStat>{};
  var total = 0;
  for (final session in sessions) {
    final course = shown[session.courseId];
    if (session.deleted || course == null) continue;
    if (!isStartedIn(session, period, now)) continue;
    total += session.seconds;
    subjects[course.id] = SubjectStat(
      name: course.name,
      colorValue: course.colorValue,
      seconds: (subjects[course.id]?.seconds ?? 0) + session.seconds,
    );
  }
  return MemberSubjectStats(totalSeconds: total, subjectStats: subjects);
}
