import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_write_gates.dart';

Future<void> saveFcmToken(
  FirebaseFirestore firestore,
  String uid,
  String token,
) async {
  final prefs = await SharedPreferences.getInstance();
  final tokenKey = 'fcm_saved_token_$uid';
  final savedAtKey = 'fcm_saved_at_$uid';
  final nowMs = DateTime.now().millisecondsSinceEpoch;
  if (!shouldSaveFcmToken(
    token,
    prefs.getString(tokenKey),
    prefs.getInt(savedAtKey),
    nowMs,
  )) {
    return;
  }
  final platform = kIsWeb
      ? 'web'
      : defaultTargetPlatform.toString().split('.').last;
  final tokenRef = firestore
      .collection('users')
      .doc(uid)
      .collection('fcmTokens')
      .doc(token);
  await tokenRef.set({
    'token': token,
    'platform': platform,
    'updatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
  await firestore.collection('users').doc(uid).set({
    'fcmEnabled': true,
    'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
  await prefs.setString(tokenKey, token);
  await prefs.setInt(savedAtKey, nowMs);
}
