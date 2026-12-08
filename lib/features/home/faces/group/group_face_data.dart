import 'package:flutter/foundation.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/features/groups/groups.dart';

const _podiumPlaces = 3;
const _listedBelow = 2;
const _shownInRow = 5;

// a member as a tile shows it
@immutable
class GroupMate {
  const GroupMate({
    required this.id,
    required this.name,
    required this.rank,
    required this.seconds,
    this.isYou = false,
    this.acceptsNudges = false,
    this.quietDays,
  });

  final String id;

  // the first word only, empty when the member never set one
  final String name;

  // null for you below a list that holds only the first hundred
  final int? rank;
  final int seconds;
  final bool isYou;
  final bool acceptsNudges;

  // days since the last study day, null when there was none
  final int? quietDays;

  int get minutes => seconds ~/ 60;

  bool get canNudge => !isYou && acceptsNudges && minutes == 0;
}

enum GroupFaceStatus { loading, none, unavailable, ready }

@immutable
class GroupFaceData {
  const GroupFaceData({
    required this.status,
    this.name = '',
    this.mates = const [],
  });

  const GroupFaceData.loading({this.name = ''})
    : status = GroupFaceStatus.loading,
      mates = const [];

  factory GroupFaceData.of({
    required String name,
    required GroupStatistics stats,
    required String uid,
    required DateTime now,
    int ownSeconds = 0,
    bool hasNudges = true,
  }) {
    final own = _you(uid, ownSeconds);
    final isPlaced =
        isListed(stats.members, uid) || stats.members.length < leaderboardLimit;
    final members = isPlaced
        ? rankedWithYou(stats.members, own)
        : stats.members;
    return GroupFaceData(
      status: GroupFaceStatus.ready,
      name: name,
      mates: [
        for (final (i, member) in members.indexed)
          _mate(member, i + 1, uid, now, hasNudges),
        if (!isPlaced) _mate(own, null, uid, now, hasNudges),
      ],
    );
  }

  final GroupFaceStatus status;
  final String name;

  // ranked, and always with you in it, last without a place
  final List<GroupMate> mates;

  GroupMate get you => mates.firstWhere((mate) => mate.isYou);

  // the member to compare with, the leader or whoever follows you
  GroupMate? get rival {
    if (mates.length < 2) return null;
    return you.rank == 1 ? mates[1] : mates.first;
  }

  int get totalSeconds => mates.fold(0, (sum, mate) => sum + mate.seconds);

  bool get isFresh => mates.every((mate) => mate.minutes == 0);

  // the second place stands left of the first
  List<GroupMate> get podium {
    final top = mates.take(_podiumPlaces).toList();
    return top.length < 2 ? top : [top[1], top[0], ...top.skip(2)];
  }

  // you and somebody to nudge come before the plain next places
  List<GroupMate> get below {
    final rest = mates.skip(_podiumPlaces).toList();
    final chosen = <GroupMate>{
      ...rest.where((mate) => mate.isYou),
      ...rest.where((mate) => mate.canNudge).take(1),
      ...rest,
    }.take(_listedBelow).toSet();
    return rest.where(chosen.contains).toList();
  }

  GroupMate? get nudgeable => below.where((mate) => mate.canNudge).firstOrNull;

  // the first five, with you in the last place when you are further down
  List<GroupMate> get row {
    final first = mates.take(_shownInRow).toList();
    return first.contains(you) ? first : [...first.take(_shownInRow - 1), you];
  }
}

MemberStudyData _you(String uid, int seconds) => MemberStudyData(
  userId: uid,
  name: '',
  avatarColorValue: 0,
  studyTimeSeconds: seconds,
  todayStudyTimeSeconds: 0,
  monthStudyTimeSeconds: 0,
  isLeader: false,
  isCurrentUser: true,
  dailyBreakdown: const [],
);

GroupMate _mate(
  MemberStudyData member,
  int? rank,
  String uid,
  DateTime now,
  bool hasNudges,
) {
  final lastDay = DateTime.tryParse(member.lastStudyDate ?? '');
  final quiet = lastDay == null ? null : now.calendarDaysSince(lastDay);
  return GroupMate(
    id: member.userId,
    name: member.name.trim().split(RegExp(r'\s+')).first,
    rank: rank,
    seconds: member.studyTimeSeconds,
    isYou: member.userId == uid,
    acceptsNudges: hasNudges && member.allowsNudges && member.canReceiveNudges,
    quietDays: quiet != null && quiet > 0 ? quiet : null,
  );
}

// plural category of an ordinal, "-шы" and "-ші" in kazakh follow it too
String rankForm(String languageCode, int rank) {
  final (ones, tens) = (rank % 10, rank % 100);
  if (languageCode == 'kk') {
    final isHard = ones == 0
        ? const {10, 20, 30, 40, 60, 90}.contains(tens)
        : ones == 6 || ones == 9;
    return isHard ? 'many' : 'other';
  }
  if (languageCode != 'en' || (tens >= 11 && tens <= 13)) return 'other';
  return switch (ones) {
    1 => 'one',
    2 => 'two',
    3 => 'few',
    _ => 'other',
  };
}
