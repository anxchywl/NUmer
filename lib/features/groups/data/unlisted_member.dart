import 'dart:math';

import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/storage/local_database.dart';

import '../models/group_statistics.dart';
import 'member_ranking.dart';

const _daySeconds = 24 * 60 * 60;

bool isListed(List<MemberStudyData> members, String uid) =>
    members.any((member) => member.userId == uid);

// the server lists a new member only after its first aggregate
List<MemberStudyData> rankedWithYou(
  List<MemberStudyData> ranked,
  MemberStudyData you,
) => isListed(ranked, you.userId)
    ? ranked
    : rankMembers([...ranked, you], you.userId);

// what is stored here for an account, until the server has counted it
int ownStudySeconds(String uid, StatisticsPeriod period, DateTime now) {
  final database = LocalDatabase.instance;
  if (database.currentUid != uid) return 0;
  return sharedStudySeconds(
    database.sessions(),
    database.courses(),
    period,
    now,
  );
}

// like derivePayload in functions, a session counts whole on the day it started
int sharedStudySeconds(
  Iterable<LocalSession> sessions,
  Iterable<LocalCourse> courses,
  StatisticsPeriod period,
  DateTime now,
) {
  final shared = {
    for (final course in courses)
      if (!course.deleted && !course.hiddenFromLeaderboard) course.id,
  };
  final days = <DateTime, int>{};
  for (final session in sessions) {
    if (session.deleted || !shared.contains(session.courseId)) continue;
    if (!isStartedIn(session, period, now)) continue;
    final day = _dayOf(session.startUtcMs, now.timeZoneOffset);
    days[day] = min(_daySeconds, (days[day] ?? 0) + max(0, session.seconds));
  }
  return days.values.fold(0, (total, seconds) => total + seconds);
}

bool isStartedIn(LocalSession session, StatisticsPeriod period, DateTime now) {
  final day = _dayOf(session.startUtcMs, now.timeZoneOffset);
  return !day.isBefore(period.getDateRange(now).$1) && !day.isAfter(now);
}

// the server knows one offset for all days, also across a clock change
DateTime _dayOf(int utcMs, Duration offset) {
  final time = DateTime.fromMillisecondsSinceEpoch(
    utcMs,
    isUtc: true,
  ).add(offset);
  return DateTime(time.year, time.month, time.day);
}
