class GroupInvite {
  const GroupInvite({
    required this.token,
    required this.lifetimeDays,
    required this.expiresAt,
  });

  factory GroupInvite.fromMap(Map<String, dynamic> map) {
    final expiresAt = map['expiresAtMs'] as num?;
    return GroupInvite(
      token: map['token'] as String,
      lifetimeDays: (map['lifetimeDays'] as num).toInt(),
      expiresAt: expiresAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(expiresAt.toInt()),
    );
  }

  final String token;

  // 0 never ends
  final int lifetimeDays;
  final DateTime? expiresAt;
}

// what a link shows before you join, nothing about who is inside
class InvitedGroup {
  const InvitedGroup({
    required this.name,
    required this.description,
    required this.memberCount,
    required this.isPublic,
    required this.isMember,
  });

  factory InvitedGroup.fromMap(Map<String, dynamic> map) => InvitedGroup(
    name: map['name'] as String,
    description: map['description'] as String,
    memberCount: (map['memberCount'] as num).toInt(),
    isPublic: map['isPublic'] as bool,
    isMember: map['isMember'] as bool,
  );

  final String name;
  final String description;
  final int memberCount;
  final bool isPublic;
  final bool isMember;
}
