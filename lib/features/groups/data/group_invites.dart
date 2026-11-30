import 'package:cloud_functions/cloud_functions.dart';

import '../models/group_invite.dart';
import 'join_failure.dart';
import 'join_retry.dart';

const _patience = Duration(seconds: 15);

// links into a group, kept by the server alone
class GroupInvites {
  const GroupInvites();

  Future<Map<String, dynamic>> _call(String name, Map<String, Object?> data) =>
      FirebaseFunctions.instance
          .httpsCallable(
            name,
            options: HttpsCallableOptions(timeout: _patience),
          )
          .call<Map<Object?, Object?>>(data)
          .then((result) => Map<String, dynamic>.from(result.data));

  // the link of the group, a new one if there is none that works
  Future<GroupInvite> of(String groupId) async =>
      GroupInvite.fromMap(await _call('getGroupInvite', {'groupId': groupId}));

  Future<GroupInvite> setLifetime(String groupId, int days) async =>
      GroupInvite.fromMap(
        await _call('updateGroupInvite', {
          'groupId': groupId,
          'lifetimeDays': days,
        }),
      );

  // the old link and the old code stop working at once
  Future<GroupInvite> replace(String groupId) async => GroupInvite.fromMap(
    await _call('updateGroupInvite', {'groupId': groupId, 'reset': true}),
  );

  Future<InvitedGroup> preview(String token) async {
    try {
      return InvitedGroup.fromMap(
        await _call('previewGroupInvite', {'token': token}),
      );
    } on FirebaseFunctionsException catch (error) {
      throw inviteFailure(error);
    }
  }

  Future<void> join(String token) async {
    try {
      await retryContended(() => _call('joinByInvite', {'token': token}));
    } on FirebaseFunctionsException catch (error) {
      throw inviteFailure(error);
    }
  }
}
