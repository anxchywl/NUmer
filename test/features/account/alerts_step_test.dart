import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/core/notifications/phone_settings.dart';
import 'package:numer_app/features/account/widgets/settings/alerts_step.dart';

import '../../core/notifications/permission_fakes.dart';
import 'settings_fakes.dart';

const _line = "Off in the phone's settings";

void main() {
  late PermissionMessaging messaging;
  late int opened;

  setUp(() {
    messaging = PermissionMessaging(AuthorizationStatus.denied);
    opened = 0;
  });

  Future<void> pump(
    WidgetTester tester, {
    String language = 'en',
    Size size = const Size(390, 844),
    double textScale = 1,
  }) => pumpSettings(
    tester,
    Scaffold(
      body: AlertsStep(uid: 'u1', openSettings: () async => opened++),
    ),
    language: language,
    size: size,
    textScale: textScale,
    permission: NotificationPermission(
      messaging: messaging,
      platform: TargetPlatform.iOS,
    ),
  );

  testWidgets('a blocked phone is told and leads to its settings', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text(_line));
    expect(opened, 1);

    messaging.status = AuthorizationStatus.authorized;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text(_line), findsNothing);
  });

  testWidgets('nothing is said while no switch is on', (tester) async {
    await pump(tester);
    for (var i = 0; i < 3; i++) {
      expect(find.text(_line), findsOneWidget);
      await tester.tap(find.byType(Switch).at(i));
      await tester.pumpAndSettle();
    }
    expect(find.text(_line), findsNothing);
  });

  testWidgets('nothing is said while notifications may come', (tester) async {
    messaging.status = AuthorizationStatus.authorized;
    await pump(tester);
    expect(find.text(_line), findsNothing);
  });

  for (final language in ['en', 'ru', 'kk']) {
    testWidgets('the line fits 320 pt with large text in $language', (
      tester,
    ) async {
      await pump(
        tester,
        language: language,
        size: const Size(320, 700),
        textScale: 1.6,
      );
      expect(find.byType(TextButton), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'android opens its page of the app',
    (tester) async {
      final calls = <String>[];
      const channel = MethodChannel('numer/phone_settings');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        calls.add(call.method);
        return true;
      });
      await openNotificationSettings();
      expect(calls, ['notifications']);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
