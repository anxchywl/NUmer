import 'dart:async';

import 'package:numer_app/features/groups/groups.dart';

GroupMembership membership(String id) => GroupMembership(
  groupId: id,
  role: GroupRole.member,
  joinedAt: DateTime(2026),
);

MemberStudyData member(
  String id,
  int minutes, {
  bool allowsNudges = true,
  bool canReceiveNudges = true,
  String? lastStudyDate,
}) => MemberStudyData(
  userId: id,
  name: id,
  avatarColorValue: 0,
  studyTimeSeconds: minutes * 60,
  todayStudyTimeSeconds: 0,
  monthStudyTimeSeconds: 0,
  isLeader: false,
  isCurrentUser: false,
  dailyBreakdown: const [],
  allowsNudges: allowsNudges,
  canReceiveNudges: canReceiveNudges,
  lastStudyDate: lastStudyDate,
);

GroupStatistics statistics(List<MemberStudyData> members) => GroupStatistics(
  groupId: 'g1',
  members: members,
  periodStart: DateTime(2026),
  periodEnd: DateTime(2026),
);

// counts its listeners, so a test sees what a tile leaves open
class FakeGroups implements GroupService {
  final memberships = StreamController<List<GroupMembership>?>.broadcast();
  final stats = StreamController<GroupStatistics>.broadcast();
  final cooldowns = StreamController<DateTime?>.broadcast();
  final watched = <String>[];
  final cooldownsWatched = <String>[];
  final nudged = <String>[];
  GroupRules rules = const GroupRules();
  Object? nudgeError;

  // the answer of the server, at once without one
  Completer<void>? nudgeAnswer;

  bool get isWatched =>
      memberships.hasListener || stats.hasListener || cooldowns.hasListener;

  @override
  Stream<List<GroupMembership>?> watchKnownMemberships(String userId) =>
      memberships.stream;

  @override
  Stream<Group?> watchGroup(String groupId) => Stream.value(
    Group(
      id: groupId,
      name: 'Group $groupId',
      description: '',
      visibility: GroupVisibility.private,
      createdBy: 'a',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      memberCount: 1,
      rules: rules,
    ),
  );

  @override
  Stream<GroupStatistics> watchGroupStatistics(
    String groupId,
    StatisticsPeriod period,
  ) {
    watched.add('$groupId ${period.name}');
    return stats.stream;
  }

  @override
  Stream<DateTime?> watchNudgeCooldown({
    required String groupId,
    required String targetUserId,
  }) {
    cooldownsWatched.add(targetUserId);
    return cooldowns.stream;
  }

  @override
  Future<void> sendNudge({
    required String groupId,
    required String targetUserId,
  }) async {
    nudged.add(targetUserId);
    await nudgeAnswer?.future;
    if (nudgeError case final error?) throw error;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
