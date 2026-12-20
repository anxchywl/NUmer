import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/group_statistics.dart';

const _patience = Duration(seconds: 15);

// a cached answer would pass for the news of the server
const _fromServer = GetOptions(source: Source.server);

// the study of another member, only the totals per day the server made without hidden courses
class MemberStudy {
  const MemberStudy(this._firestore);

  final FirebaseFirestore _firestore;

  Future<MemberSubjectStats> pull(String uid, StatisticsPeriod period) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('aggregates')
        .doc('courseBreakdown')
        .get(_fromServer)
        .timeout(_patience);
    final data = snapshot.exists ? snapshot.data() : null;
    return memberSubjects(data ?? const {}, period, DateTime.now());
  }
}

// the server counts a session on the day it started, as on the board
MemberSubjectStats memberSubjects(
  Map<String, dynamic> breakdown,
  StatisticsPeriod period,
  DateTime now,
) {
  final first = _dayKey(period.getDateRange(now).$1);
  final seconds = <String, int>{};
  for (final row in _rows(breakdown['courseDaily'])) {
    final id = row['courseId'];
    final day = row['date'];
    if (id is! String || day is! String || day.compareTo(first) < 0) continue;
    final studied = (row['seconds'] as num?)?.toInt() ?? 0;
    seconds[id] = (seconds[id] ?? 0) + studied;
  }
  final subjects = {
    for (final course in _rows(breakdown['courses']))
      if (seconds[course['id']] case final studied?)
        course['id'] as String: SubjectStat(
          name: course['name'] as String? ?? '',
          colorValue: (course['colorValue'] as num?)?.toInt() ?? 0xFF9CA3AF,
          seconds: studied,
        ),
  };
  return MemberSubjectStats(
    totalSeconds: subjects.values.fold(0, (total, one) => total + one.seconds),
    subjectStats: subjects,
  );
}

Iterable<Map<dynamic, dynamic>> _rows(Object? value) =>
    value is List ? value.whereType<Map<dynamic, dynamic>>() : const [];

String _dayKey(DateTime day) {
  String two(int value) => '$value'.padLeft(2, '0');
  return '${day.year}-${two(day.month)}-${two(day.day)}';
}
