import 'package:cloud_firestore/cloud_firestore.dart';

enum GroupVisibility { public, private }

extension GroupVisibilityX on GroupVisibility {
  String get label => switch (this) {
    GroupVisibility.public => 'public',
    GroupVisibility.private => 'private',
  };

  static GroupVisibility fromRaw(String? value) {
    if (value == GroupVisibility.private.label) {
      return GroupVisibility.private;
    }
    return GroupVisibility.public;
  }
}

enum GroupRole { member, admin }

extension GroupRoleX on GroupRole {
  String get label => switch (this) {
    GroupRole.member => 'member',
    GroupRole.admin => 'admin',
  };

  static GroupRole fromRaw(String? value) {
    if (value == GroupRole.admin.label) {
      return GroupRole.admin;
    }
    return GroupRole.member;
  }
}

// what the owner lets the others do
class GroupRules {
  const GroupRules({
    this.adminsEdit = true,
    this.membersInvite = false,
    this.nudges = true,
  });

  // a group without them works the way all groups did before
  factory GroupRules.fromMap(Map<String, dynamic> data) => GroupRules(
    adminsEdit: data['adminsEdit'] != false,
    membersInvite: data['membersInvite'] == true,
    nudges: data['nudges'] != false,
  );

  final bool adminsEdit;

  // into a private group, anybody passes on the link of a public one
  final bool membersInvite;
  final bool nudges;

  Map<String, bool> toMap() => {
    'adminsEdit': adminsEdit,
    'membersInvite': membersInvite,
    'nudges': nudges,
  };

  GroupRules copyWith({bool? adminsEdit, bool? membersInvite, bool? nudges}) =>
      GroupRules(
        adminsEdit: adminsEdit ?? this.adminsEdit,
        membersInvite: membersInvite ?? this.membersInvite,
        nudges: nudges ?? this.nudges,
      );

  @override
  bool operator ==(Object other) =>
      other is GroupRules &&
      other.adminsEdit == adminsEdit &&
      other.membersInvite == membersInvite &&
      other.nudges == nudges;

  @override
  int get hashCode => Object.hash(adminsEdit, membersInvite, nudges);
}

class Group {
  const Group({
    required this.id,
    required this.name,
    required this.description,
    required this.visibility,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    required this.memberCount,
    this.rules = const GroupRules(),
  });

  final String id;
  final String name;
  final String description;
  final GroupVisibility visibility;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int memberCount;
  final GroupRules rules;

  bool get isPublic => visibility == GroupVisibility.public;

  bool mayInvite({required bool isAdmin}) =>
      isAdmin || isPublic || rules.membersInvite;

  factory Group.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final createdAt =
        (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
    final updatedAt = (data['updatedAt'] as Timestamp?)?.toDate() ?? createdAt;
    return Group(
      id: doc.id,
      name: (data['name'] as String? ?? '').trim(),
      description: (data['description'] as String? ?? '').trim(),
      visibility: GroupVisibilityX.fromRaw(data['visibility'] as String?),
      createdBy: data['createdBy'] as String? ?? '',
      createdAt: createdAt,
      updatedAt: updatedAt,
      memberCount: (data['memberCount'] as num?)?.toInt() ?? 0,
      rules: GroupRules.fromMap(data),
    );
  }
}

class GroupMembership {
  const GroupMembership({
    required this.groupId,
    required this.role,
    required this.joinedAt,
  });

  final String groupId;
  final GroupRole role;
  final DateTime joinedAt;

  bool get isAdmin => role == GroupRole.admin;

  factory GroupMembership.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return GroupMembership(
      groupId: doc.id,
      role: GroupRoleX.fromRaw(data['role'] as String?),
      joinedAt: (data['joinedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}

class GroupMember {
  const GroupMember({
    required this.userId,
    required this.role,
    required this.joinedAt,
  });

  final String userId;
  final GroupRole role;
  final DateTime joinedAt;

  factory GroupMember.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return GroupMember(
      userId: doc.id,
      role: GroupRoleX.fromRaw(data['role'] as String?),
      joinedAt: (data['joinedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
