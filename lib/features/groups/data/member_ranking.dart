import '../models/group_statistics.dart';

// members a leaderboard reads at most
const leaderboardLimit = 100;

// equal times keep one order, you first and then by id, so nobody jumps on an update
List<MemberStudyData> rankMembers(List<MemberStudyData> members, String uid) {
  final ranked = [...members]
    ..sort((a, b) {
      final byTime = b.studyTimeSeconds.compareTo(a.studyTimeSeconds);
      if (byTime != 0) return byTime;
      if (a.userId == b.userId) return 0;
      if (a.userId == uid) return -1;
      if (b.userId == uid) return 1;
      return a.userId.compareTo(b.userId);
    });
  return [
    for (final (index, member) in ranked.indexed)
      member.copyWith(
        isLeader: index == 0,
        isCurrentUser: member.userId == uid,
      ),
  ];
}
