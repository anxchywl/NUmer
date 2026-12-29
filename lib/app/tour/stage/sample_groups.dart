import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'sample_state.dart';

// the place of the student among the people of the group
const _self = 2;
const _weekly = [11040, 9120, 8400, 6600];

class TourGroups implements GroupService {
  TourGroups(this.words, this.now, this.student);

  final AppLocalizations words;
  final DateTime now;
  final TourState student;
  static const _groupId = 'tour-group';

  @override
  Stream<List<GroupMembership>?> watchKnownMemberships(String userId) =>
      Stream.value([
        GroupMembership(
          groupId: _groupId,
          role: GroupRole.member,
          joinedAt: now.subtract(const Duration(days: 12)),
        ),
      ]);

  @override
  Stream<Group?> watchGroup(String groupId) => Stream.value(
    Group(
      id: _groupId,
      name: words.tourSquad,
      description: '',
      visibility: GroupVisibility.private,
      createdBy: 'tour-friend-0',
      createdAt: now.subtract(const Duration(days: 25)),
      updatedAt: now,
      memberCount: 4,
      rules: const GroupRules(nudges: false),
    ),
  );

  @override
  Stream<GroupStatistics> watchGroupStatistics(
    String groupId,
    StatisticsPeriod period,
  ) => Stream.value(
    GroupStatistics(
      groupId: groupId,
      periodStart: now.subtract(const Duration(days: 7)),
      periodEnd: now,
      members: [
        for (final (index, name) in [
          words.tourDaniyar,
          words.tourMadi,
          words.tourStudent,
          words.tourAmina,
        ].indexed)
          MemberStudyData(
            userId: index == _self ? tourUid : 'tour-friend-$index',
            name: name,
            avatarIndex: _faceOf(index, student),
            avatarColorValue: student.profileAvatarColorValue ?? 0,
            studyTimeSeconds: _weekly[index],
            todayStudyTimeSeconds: [6600, 5100, 4200, 2700][index],
            monthStudyTimeSeconds: [33000, 27000, 23500, 18500][index],
            isLeader: index == 0,
            isCurrentUser: index == _self,
            dailyBreakdown: const [],
            allowsNudges: false,
          ),
      ],
    ),
  );

  @override
  Stream<DateTime?> watchNudgeCooldown({required String targetUserId}) =>
      const Stream.empty();

  @override
  Future<({MemberSubjectStats stats, DateTime timestamp})?>
  getCachedMemberSubjectStats({
    required String groupId,
    required String userId,
    required StatisticsPeriod period,
  }) async => (stats: _studied(userId), timestamp: now);

  @override
  bool isMemberStatsStale({
    required String groupId,
    required String userId,
    required StatisticsPeriod period,
  }) => false;

  @override
  Stream<MemberSubjectStats> watchMemberStats({
    required String groupId,
    required String targetUserId,
    required StatisticsPeriod period,
    bool forceRefresh = false,
    void Function()? onDeltaApplied,
  }) => Stream.value(_studied(targetUserId));

  MemberSubjectStats _studied(String uid) {
    final total = _weekly[_placeOf(uid)];
    return MemberSubjectStats(
      totalSeconds: total,
      subjectStats: {
        for (final (index, course) in student.courses.indexed)
          course.id: SubjectStat(
            name: course.name,
            colorValue: course.colorValue,
            seconds: total * const [40, 30, 10, 20][index] ~/ 100,
          ),
      },
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

int _placeOf(String uid) =>
    uid == tourUid ? _self : int.parse(uid.split('-').last);

int? _faceOf(int place, TourState student) =>
    place == _self ? student.profileAvatarIndex : tourMonsters[place];

class TourProfiles implements PublicProfileSource {
  const TourProfiles(this.words, this.student);

  final AppLocalizations words;
  final TourState student;

  @override
  Stream<PublicProfile?> watch(String uid) => Stream.value(_of(uid));

  @override
  Future<PublicProfile?> fetch(String uid) async => _of(uid);

  PublicProfile _of(String uid) {
    final place = _placeOf(uid);
    return PublicProfile(
      uid: uid,
      profileName: [
        words.tourDaniyar,
        words.tourMadi,
        words.tourStudent,
        words.tourAmina,
      ][place],
      major: const [
        'Computer Science',
        'Physics',
        'Economics',
        'Biological Sciences',
      ][place],
      avatarIndex: _faceOf(place, student),
      avatarColorValue: student.profileAvatarColorValue,
      allowNudges: false,
    );
  }
}
