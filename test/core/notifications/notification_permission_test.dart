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
      int declines = 0,
      bool requested = false,
      TargetPlatform platform = TargetPlatform.iOS,
    }) => shouldAskForNotifications(
      status,
      declines: declines,
      requested: requested,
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
        ask(AuthorizationStatus.denied, platform: android, requested: true),
        isFalse,
      );
    });

    test('a cancelled explanation comes back once', () {
      expect(ask(AuthorizationStatus.notDetermined, declines: 1), isTrue);
      expect(ask(AuthorizationStatus.notDetermined, declines: 2), isFalse);
    });
  });

  NotificationPermission launch(PermissionMessaging messaging) =>
      NotificationPermission(
        messaging: messaging,
        platform: TargetPlatform.iOS,
      );

  test('requesting remembers the ask before the system prompt', () async {
    SharedPreferences.setMockInitialValues({});
    final messaging = PermissionMessaging(AuthorizationStatus.notDetermined);
    final permission = launch(messaging);

    expect(await permission.shouldAsk(), isTrue);
    await permission.request();

    expect(messaging.requests, 1);
    expect(await launch(messaging).shouldAsk(), isFalse);
  });

  test('cancel waits for a later launch and stops after the second', () async {
    SharedPreferences.setMockInitialValues({});
    final messaging = PermissionMessaging(AuthorizationStatus.notDetermined);

    final first = launch(messaging);
    await first.decline();
    expect(await first.shouldAsk(), isFalse);

    final second = launch(messaging);
    expect(await second.shouldAsk(), isTrue);
    await second.decline();

    expect(await launch(messaging).shouldAsk(), isFalse);
    expect(messaging.requests, 0);
  });

  test('a switch turned on asks only while the system has not', () async {
    SharedPreferences.setMockInitialValues({});
    final messaging = PermissionMessaging(AuthorizationStatus.notDetermined);
    final permission = launch(messaging);
    await permission.decline();
    await launch(messaging).decline();

    await permission.requestIfUndecided();
    expect(messaging.requests, 1);

    await permission.requestIfUndecided();
    expect(messaging.requests, 1);
  });

  test(
    'android asks again from a switch only before its own request',
    () async {
      SharedPreferences.setMockInitialValues({});
      final messaging = PermissionMessaging(AuthorizationStatus.denied)
        ..grants = false;
      final permission = NotificationPermission(
        messaging: messaging,
        platform: TargetPlatform.android,
      );

      await permission.requestIfUndecided();
      await permission.requestIfUndecided();

      expect(messaging.requests, 1);
    },
  );

  test('only an answered no is blocked', () async {
    for (final (platform, status, requested, isBlocked) in [
      (TargetPlatform.iOS, AuthorizationStatus.notDetermined, false, false),
      (TargetPlatform.iOS, AuthorizationStatus.denied, false, true),
      (TargetPlatform.iOS, AuthorizationStatus.authorized, true, false),
      (TargetPlatform.android, AuthorizationStatus.denied, false, false),
      (TargetPlatform.android, AuthorizationStatus.denied, true, true),
    ]) {
      SharedPreferences.setMockInitialValues({
        'notification_permission_requested': requested,
      });
      final permission = NotificationPermission(
        messaging: PermissionMessaging(status),
        platform: platform,
      );
      expect(
        await permission.isBlocked(),
        isBlocked,
        reason: '$platform $status $requested',
      );
    }
  });
}
