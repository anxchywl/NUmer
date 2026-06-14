import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'permission_fakes.dart';

void main() {
  group('shouldAskForNotifications', () {
    bool ask(
      AuthorizationStatus status, {
      bool asked = false,
      TargetPlatform platform = TargetPlatform.iOS,
    }) => shouldAskForNotifications(
      status,
      askedBefore: asked,
      platform: platform,
    );

    test('ios asks only while the system has never asked', () {
      expect(ask(AuthorizationStatus.notDetermined), isTrue);
      expect(ask(AuthorizationStatus.authorized), isFalse);
      expect(ask(AuthorizationStatus.provisional), isFalse);
      expect(ask(AuthorizationStatus.denied), isFalse);
    });

    test('android 13 asks while notifications are off and never asked', () {
      const android = TargetPlatform.android;
      expect(ask(AuthorizationStatus.denied, platform: android), isTrue);
      expect(ask(AuthorizationStatus.authorized, platform: android), isFalse);
      expect(
        ask(AuthorizationStatus.denied, platform: android, asked: true),
        isFalse,
      );
    });

    test('a declined explanation is not shown again', () {
      expect(ask(AuthorizationStatus.notDetermined, asked: true), isFalse);
    });
  });

  test('requesting remembers the ask before the system prompt', () async {
    SharedPreferences.setMockInitialValues({});
    final messaging = PermissionMessaging(AuthorizationStatus.notDetermined);
    final permission = NotificationPermission(
      messaging: messaging,
      platform: TargetPlatform.iOS,
    );

    expect(await permission.shouldAsk(), isTrue);
    await permission.request();

    expect(messaging.requests, 1);
    expect(await permission.shouldAsk(), isFalse);
  });
}
