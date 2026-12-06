import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> ensureProfileDocument(
  FirebaseFirestore firestore,
  User user,
) async {
  final docRef = firestore.collection('users').doc(user.uid);
  final snapshot = await docRef.get();
  if (!snapshot.exists) {
    await docRef.set({
      'displayName': user.displayName ?? '',
      'email': user.email,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'profileName': user.displayName ?? '',
      'profileComplete': false,
      'groupIds': <String>[],
      'isNewUser': true,
      'timezoneOffsetMinutes': DateTime.now().timeZoneOffset.inMinutes,
      'allowNudges': true,
      'fcmEnabled': false,
    });
    return;
  }

  final data = snapshot.data() ?? {};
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
