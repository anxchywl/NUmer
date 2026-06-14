import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _askedKey = 'notification_permission_asked';

// ios says it never asked, android 13 reports a prompt it never showed as denied
bool shouldAskForNotifications(
  AuthorizationStatus status, {
  required bool askedBefore,
  required TargetPlatform platform,
}) {
  if (askedBefore) return false;
  if (status == AuthorizationStatus.notDetermined) return true;
  return platform == TargetPlatform.android &&
      status == AuthorizationStatus.denied;
}

// the system prompt waits until a signed-in account is told why it is asked
class NotificationPermission {
  NotificationPermission({
    FirebaseMessaging? messaging,
    TargetPlatform? platform,
  }) : _messagingOverride = messaging,
       _platform = platform ?? defaultTargetPlatform;

  final FirebaseMessaging? _messagingOverride;
  final TargetPlatform _platform;

  FirebaseMessaging get _messaging =>
      _messagingOverride ?? FirebaseMessaging.instance;

  Future<bool> shouldAsk() async {
    final prefs = await SharedPreferences.getInstance();
    final settings = await _messaging.getNotificationSettings();
    return shouldAskForNotifications(
      settings.authorizationStatus,
      askedBefore: prefs.getBool(_askedKey) ?? false,
      platform: _platform,
    );
  }

  Future<void> markAsked() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_askedKey, true);
  }

  Future<void> request() async {
    await markAsked();
    await _messaging.requestPermission(alert: true, badge: true, sound: true);
  }
}
