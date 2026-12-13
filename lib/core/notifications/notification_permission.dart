import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _declinesKey = 'notification_permission_declines';
const _requestedKey = 'notification_permission_requested';

// a cancelled explanation comes back once on a later launch, then only the switches ask
const maxNotificationExplanations = 2;

// ios says it never asked, android 13 reports a prompt it never showed as denied
bool notificationsUndecided(
  AuthorizationStatus status, {
  required bool requested,
  required TargetPlatform platform,
}) {
  if (status == AuthorizationStatus.notDetermined) return true;
  return platform == TargetPlatform.android &&
      status == AuthorizationStatus.denied &&
      !requested;
}

bool shouldAskForNotifications(
  AuthorizationStatus status, {
  required int declines,
  required bool requested,
  required TargetPlatform platform,
}) {
  if (declines >= maxNotificationExplanations) return false;
  return notificationsUndecided(
    status,
    requested: requested,
    platform: platform,
  );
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
  bool _explainedThisLaunch = false;

  FirebaseMessaging get _messaging =>
      _messagingOverride ?? FirebaseMessaging.instance;

  Future<bool> shouldAsk() async {
    if (_explainedThisLaunch) return false;
    final prefs = await SharedPreferences.getInstance();
    final settings = await _messaging.getNotificationSettings();
    return shouldAskForNotifications(
      settings.authorizationStatus,
      declines: prefs.getInt(_declinesKey) ?? 0,
      requested: prefs.getBool(_requestedKey) ?? false,
      platform: _platform,
    );
  }

  Future<void> decline() async {
    _explainedThisLaunch = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_declinesKey, (prefs.getInt(_declinesKey) ?? 0) + 1);
  }

  Future<void> request() async {
    _explainedThisLaunch = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_requestedKey, true);
    await _messaging.requestPermission(alert: true, badge: true, sound: true);
  }

  // a switch turned on asks the system only while it has never answered
  Future<void> requestIfUndecided() async {
    if (_isUndecided(await _status(), await _wasRequested())) await request();
  }

  // the phone answered no, only its own settings can change that
  Future<bool> isBlocked() async {
    final status = await _status();
    return status == AuthorizationStatus.denied &&
        !_isUndecided(status, await _wasRequested());
  }

  bool _isUndecided(AuthorizationStatus status, bool requested) =>
      notificationsUndecided(status, requested: requested, platform: _platform);

  Future<AuthorizationStatus> _status() async =>
      (await _messaging.getNotificationSettings()).authorizationStatus;

  Future<bool> _wasRequested() async =>
      (await SharedPreferences.getInstance()).getBool(_requestedKey) ?? false;
}
