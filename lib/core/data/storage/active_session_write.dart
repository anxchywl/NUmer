import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

const _activeSessionTimeout = Duration(seconds: 10);

// stopping keeps the device claim and clears every study field of the replaced map
Future<bool> writeActiveSession(
  DocumentReference<Map<String, dynamic>> ref, {
  required String deviceId,
  required bool isStudying,
  String? courseId,
  String? kind,
  DateTime? start,
  DateTime? expectedEnd,
}) async {
  final write = ref.set({
    'activeSession': {
      'deviceId': deviceId,
      'updatedAt': FieldValue.serverTimestamp(),
      'courseId': isStudying ? courseId : null,
      'kind': isStudying ? kind : null,
      'startUtc': isStudying && start != null
          ? Timestamp.fromDate(start.toUtc())
          : null,
      'expectedEndUtc': isStudying && expectedEnd != null
          ? Timestamp.fromDate(expectedEnd.toUtc())
          : null,
    },
    'isStudying': isStudying,
    'lastActive': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
  // an unacknowledged write stays queued in the firestore cache and is sent later
  try {
    await write.timeout(_activeSessionTimeout);
    return true;
  } on TimeoutException {
    return false;
  } on FirebaseException {
    return false;
  }
}

// called on app start, just claims the device, active-session restore happens in appstate
Future<void> writeDeviceClaim(
  DocumentReference<Map<String, dynamic>> ref, {
  required String deviceId,
  int? appBuild,
}) => ref.set({
  'activeSession': {
    'deviceId': deviceId,
    'updatedAt': FieldValue.serverTimestamp(),
  },
  'appBuild': ?appBuild,
}, SetOptions(merge: true));
