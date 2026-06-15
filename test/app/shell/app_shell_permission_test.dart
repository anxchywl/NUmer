import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/notifications/permission_fakes.dart';
import 'shell_fakes.dart';

class _SwitchState extends FakeShellState {
  final _pending = <({String sessionId, int duration})>[];
  bool nudges = false;

  void allowNudgesNow() {
    nudges = true;
    notifyListeners();
  }

  void finishSession() {
    _pending.add((sessionId: 'session', duration: 60));
    notifyListeners();
  }

  @override
  bool get sessionNotificationsEnabled => true;

  @override
  bool get allowNudges => nudges;

  @override
  List<({String sessionId, int duration})> get pendingReflections => _pending;

  @override
  void popPendingReflection() {
    if (_pending.isNotEmpty) _pending.removeAt(0);
  }

  @override
  bool get quickNotesEnabled => true;

  @override
  bool get courseSheetOpen => false;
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

  testWidgets('a reflection waits for the explanation to close', (
    tester,
  ) async {
    await pumpWithPermission(tester);

    state.finishSession();
    await tester.pumpAndSettle();
    expect(find.byType(ReflectionBottomSheet), findsNothing);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.byType(ReflectionBottomSheet), findsOneWidget);
  });
}
