import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/notifications/permission_fakes.dart';
import 'shell_fakes.dart';

class _SwitchState extends FakeShellState {
  bool nudges = false;

  void allowNudgesNow() {
    nudges = true;
    notifyListeners();
  }

  @override
  bool get sessionNotificationsEnabled => true;

  @override
  bool get allowNudges => nudges;
}

void main() {
  late PermissionMessaging messaging;
  late _SwitchState state;

  Future<void> pumpWithPermission(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    messaging = PermissionMessaging(AuthorizationStatus.notDetermined);
    state = _SwitchState();
    final config = AppConfigService(
      prefs: await SharedPreferences.getInstance(),
      fetch: () async => null,
      build: 10,
    );
    await pumpShell(
      tester,
      config,
      state: state,
      permission: NotificationPermission(
        messaging: messaging,
        platform: TargetPlatform.iOS,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the shell tells campus reminders its language', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final said = <(String, String)>[];
    final campus = CampusReminderSetting(
      prefs,
      upcoming: UpcomingStore(prefs, cancelNotification: (_) async {}),
      sayAgain: (uid, language) async => said.add((uid, language)),
    );
    final config = AppConfigService(
      prefs: prefs,
      fetch: () async => null,
      build: 10,
    );
    await pumpShell(tester, config, campus: campus);
    await tester.pumpAndSettle();
    expect(said, [('u1', 'en')]);

    tester.platformDispatcher.localesTestValue = const [Locale('ru')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpAndSettle();
    expect(said, [('u1', 'en'), ('u1', 'ru')]);
  });

  testWidgets('the shell explains notifications before the system asks', (
    tester,
  ) async {
    await pumpWithPermission(tester);

    expect(find.text('Turn on notifications?'), findsOneWidget);
    expect(messaging.requests, 0);

    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();

    expect(messaging.requests, 1);
  });

  testWidgets('a switch turned on after cancel asks the system', (
    tester,
  ) async {
    await pumpWithPermission(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(messaging.requests, 0);

    state.allowNudgesNow();
    await tester.pumpAndSettle();

    expect(messaging.requests, 1);
  });
}
