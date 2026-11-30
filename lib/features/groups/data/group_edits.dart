import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/group.dart';

const _patience = Duration(seconds: 15);

// a batch would wait for the network without an end and still go out later, a transaction fails
Future<void> _onServer(
  FirebaseFirestore firestore,
  Future<void> Function(Transaction txn) write,
) => firestore.runTransaction(write, timeout: _patience).timeout(_patience);

DocumentReference<Map<String, dynamic>> _membership(
  FirebaseFirestore firestore,
  String uid,
  String groupId,
) => firestore
    .collection('users')
    .doc(uid)
    .collection('groupMemberships')
    .doc(groupId);

// the same id again changes the group a lost answer left behind
Future<void> writeNewGroup(
  FirebaseFirestore firestore, {
  required String uid,
  required String groupId,
  required String name,
  required String description,
  required GroupVisibility visibility,
}) => _onServer(firestore, (txn) async {
  final group = firestore.collection('groups').doc(groupId);
  final now = FieldValue.serverTimestamp();
  final fields = {
    'name': name,
    'description': description,
    'visibility': visibility.label,
    'updatedAt': now,
  };
  if ((await txn.get(group)).exists) {
    txn.update(group, fields);
    return;
  }
  final membership = {'role': GroupRole.admin.label, 'joinedAt': now};
  txn
    ..set(group, {
      ...fields,
      'createdBy': uid,
      'createdAt': now,
      'memberCount': 1,
    })
    ..set(group.collection('members').doc(uid), membership)
    ..set(_membership(firestore, uid, groupId), membership)
    ..set(firestore.collection('users').doc(uid), {
      'groupIds': FieldValue.arrayUnion([groupId]),
    }, SetOptions(merge: true));
});

Future<void> writeGroupChanges(
  FirebaseFirestore firestore, {
  required String uid,
  required String groupId,
  String? name,
  String? description,
  GroupVisibility? visibility,
  GroupRules? rules,
}) => _onServer(firestore, (txn) async {
  final ref = firestore.collection('groups').doc(groupId);
  final group = await txn.get(ref);
  if (!group.exists) throw StateError('Group not found');
  // the owner may change the group even if their membership document is missing
  if (group.data()?['createdBy'] != uid) {
    final membership = await txn.get(_membership(firestore, uid, groupId));
    if (!membership.exists) {
      throw StateError('You must be a member to manage this group');
    }
    final role = GroupRoleX.fromRaw(membership.data()?['role'] as String?);
    if (visibility != null && role != GroupRole.admin) {
      throw StateError('Only administrators can perform this action');
    }
  }
  txn.update(ref, {
    'updatedAt': FieldValue.serverTimestamp(),
    if (name != null) 'name': name.trim(),
    if (description != null) 'description': description.trim(),
    if (visibility != null) 'visibility': visibility.label,
    ...?rules?.toMap(),
  });
});
