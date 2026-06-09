import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/core/notifications/push_taps.dart';
import 'package:numer_app/core/observability/crash_reporter.dart';
import 'auth_write_gates.dart';
import 'nudge_title.dart';

// shorter than the sync stop that runs beside it, so sign-out takes no longer
const pushReleaseTimeout = Duration(seconds: 3);

String _savedTokenKey(String uid) => 'fcm_saved_token_$uid';
String _savedAtKey(String uid) => 'fcm_saved_at_$uid';

DocumentReference<Map<String, dynamic>> _tokenRef(
  FirebaseFirestore firestore,
  String uid,
  String token,
) => firestore.collection('users').doc(uid).collection('fcmTokens').doc(token);

Future<void> saveFcmToken(
  FirebaseFirestore firestore,
  String uid,
  String token, {
  required bool Function() isStale,
}) async {
  final prefs = await SharedPreferences.getInstance();
  final nowMs = DateTime.now().millisecondsSinceEpoch;
  if (isStale() ||
      !shouldSaveFcmToken(
        token,
        prefs.getString(_savedTokenKey(uid)),
        prefs.getInt(_savedAtKey(uid)),
        nowMs,
      )) {
    return;
  }
  final platform = kIsWeb
      ? 'web'
      : defaultTargetPlatform.toString().split('.').last;
  await _tokenRef(firestore, uid, token).set({
    'token': token,
    'platform': platform,
    'updatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
  // a late answer must not mark a removed token as saved
  if (isStale()) return;
  await firestore.collection('users').doc(uid).set({
    'fcmEnabled': true,
    'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
  if (isStale()) return;
  await prefs.setString(_savedTokenKey(uid), token);
  await prefs.setInt(_savedAtKey(uid), nowMs);
}

// the push token of this device, registered for one account at a time
class PushRegistration {
  PushRegistration(this._firestore, this._crash, [this._messagingOverride]);

  final FirebaseFirestore _firestore;
  final CrashReporter _crash;
  final FirebaseMessaging? _messagingOverride;
  StreamSubscription<String>? _tokenSub;
  StreamSubscription<RemoteMessage>? _messageSub;
  String? _token;
  int _generation = 0;

  FirebaseMessaging get _messaging =>
      _messagingOverride ?? FirebaseMessaging.instance;

  Future<void> register(String uid) async {
    stop();
    final generation = _generation;
    bool isStale() => generation != _generation;
    await _reportingFailure(() async {
      final messaging = _messaging;
      await messaging.setAutoInitEnabled(true);
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      final token = await messaging.getToken();
      if (isStale()) return;

      _tokenSub = messaging.onTokenRefresh.listen(
        (newToken) =>
            _reportingFailure(() => _save(uid, newToken, isStale: isStale)),
      );
      _messageSub = FirebaseMessaging.onMessage.listen(
        (message) =>
            showForegroundPush(message, fallbackTitle: fallbackNudgeTitle),
      );
      if (token != null) await _save(uid, token, isStale: isStale);
    });
  }

  // runs before sign-out, only the signed-in owner may delete the document
  Future<void> release(String uid) async {
    final registered = _token;
    stop();
    final prefs = await SharedPreferences.getInstance();
    final tokens = {registered, prefs.getString(_savedTokenKey(uid))};
    try {
      await Future.wait([
        for (final token in tokens.nonNulls)
          _reportingFailure(
            () => _tokenRef(
              _firestore,
              uid,
              token,
            ).delete().timeout(pushReleaseTimeout),
          ),
        _reportingFailure(
          () => _messaging.deleteToken().timeout(pushReleaseTimeout),
        ),
      ]);
    } finally {
      // the next sign-in saves its token again
      await prefs.remove(_savedTokenKey(uid));
      await prefs.remove(_savedAtKey(uid));
    }
  }

  void stop() {
    _generation++;
    _token = null;
    _tokenSub?.cancel();
    _messageSub?.cancel();
  }

  Future<void> _save(
    String uid,
    String token, {
    required bool Function() isStale,
  }) async {
    if (token.isEmpty || isStale()) return;
    _token = token;
    await saveFcmToken(_firestore, uid, token, isStale: isStale);
  }

  // push is optional, a failure is reported and sign-in or sign-out goes on
  Future<void> _reportingFailure(Future<void> Function() action) async {
    try {
      await action();
    } on TimeoutException catch (error, stack) {
      _crash.recordError(error, stack);
    } on FirebaseException catch (error, stack) {
      _crash.recordError(error, stack);
    } on PlatformException catch (error, stack) {
      _crash.recordError(error, stack);
    } on MissingPluginException catch (error, stack) {
      _crash.recordError(error, stack);
    }
  }
}
