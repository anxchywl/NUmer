import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// isNewUser cannot tell, 1.0.3 sets it for every account and skips the setup of a named one
const _profileKeys = [
  'createdAt',
  'email',
  'displayName',
  'profileName',
  'isNewUser',
];

// the device claim can be written before the profile, so a document alone means nothing
bool _isNew(Map<String, dynamic> data) =>
    _profileKeys.every((key) => data[key] == null) &&
    data['profileComplete'] != true &&
    data['onboardingCompleted'] != true;

Future<void> ensureProfileDocument(
  FirebaseFirestore firestore,
  User user,
) async {
  final docRef = firestore.collection('users').doc(user.uid);
  final snapshot = await docRef.get();
  final data = snapshot.data() ?? {};
  if (_isNew(data)) {
    // the device cannot know what the server holds, the next start asks again
    if (snapshot.metadata.isFromCache) return;
    final fresh = <String, dynamic>{
      'displayName': user.displayName ?? '',
      'email': user.email,
      'createdAt': FieldValue.serverTimestamp(),
      'profileName': user.displayName ?? '',
      'profileComplete': false,
      'setupPending': true,
      'groupIds': <String>[],
      'isNewUser': true,
      'timezoneOffsetMinutes': DateTime.now().timeZoneOffset.inMinutes,
      'allowNudges': true,
      'fcmEnabled': false,
    }..removeWhere((key, _) => data[key] != null);
    await docRef.set({
      ...fresh,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return;
  }

  final updates = <String, dynamic>{};
  final existingDisplayName = (data['displayName'] as String?)?.trim();
  final existingProfileName = (data['profileName'] as String?)?.trim();
  final userDisplayName = user.displayName?.trim();
  if (existingProfileName == null || existingProfileName.isEmpty) {
    if (userDisplayName != null && userDisplayName.isNotEmpty) {
      updates['profileName'] = userDisplayName;
      updates['displayName'] = userDisplayName;
    }
  } else if (existingDisplayName != existingProfileName) {
    updates['displayName'] = existingProfileName;
  } else if ((existingDisplayName == null || existingDisplayName.isEmpty) &&
      (userDisplayName != null && userDisplayName.isNotEmpty)) {
    updates['displayName'] = userDisplayName;
  }
  if ((data['email'] as String?) != user.email) {
    updates['email'] = user.email;
  }
  if (data['updatedAt'] == null) {
    updates['updatedAt'] = FieldValue.serverTimestamp();
  }
  final currentOffset = DateTime.now().timeZoneOffset.inMinutes;
  if (data['timezoneOffsetMinutes'] != currentOffset) {
    updates['timezoneOffsetMinutes'] = currentOffset;
  }
  if (data['allowNudges'] == null) {
    updates['allowNudges'] = true;
  }
  if (data['fcmEnabled'] == null) {
    updates['fcmEnabled'] = false;
  }
  if (updates.isNotEmpty) {
    updates['updatedAt'] = FieldValue.serverTimestamp();
    await docRef.set(updates, SetOptions(merge: true));
  }
}
