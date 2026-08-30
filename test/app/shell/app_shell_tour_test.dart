import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/core/notifications/notification_taps.dart';
import 'package:numer_app/features/home/tour/home_tour_layer.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/notifications/permission_fakes.dart';
import 'shell_fakes.dart';

const _prompt = 'Turn on notifications?';

class _PromptState extends FakeShellState {
  @override
  bool get sessionNotificationsEnabled => true;
  @override
  bool get allowNudges => false;
}

Future<void> _wait(WidgetTester tester, [int tenths = 10]) async {
  for (var i = 0; i < tenths; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late _PromptState state;

  setUp(() => NotificationTaps.instance.take());

  Future<void> pump(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'home_tour_due_v1_u1': true});
    state = _PromptState();
    await pumpShell(
      tester,
      AppConfigService(
        prefs: await SharedPreferences.getInstance(),
        fetch: () async => null,
        build: 10,
      ),
      state: state,
      permission: NotificationPermission(
        messaging: PermissionMessaging(AuthorizationStatus.notDetermined),
        platform: TargetPlatform.iOS,
      ),
    );
    await _wait(tester);
  }

  testWidgets('the tour is alone, the prompt follows it', (tester) async {
    await pump(tester);
    expect(find.byType(HomeTourLayer), findsOneWidget);
    expect(find.text(_prompt), findsNothing);

    await tester.tap(find.text('Skip'));
    await _wait(tester);
    expect(find.byType(HomeTourLayer), findsNothing);
    expect(find.text(_prompt), findsOneWidget);
  });

  testWidgets('it lies over the tab bar', (tester) async {
    await pump(tester);
    await tester.tapAt(tester.getCenter(find.byType(NumerTabBar)));
    await _wait(tester);
    expect(find.byType(HomeTourLayer), findsOneWidget);
    expect(
      tester.widget<NumerTabBar>(find.byType(NumerTabBar)).currentIndex,
      0,
    );
  });

  testWidgets('a tapped notification wins over it', (tester) async {
    await pump(tester);
    NotificationTaps.instance.add(const NotificationPayload(routeTabHabits));
    await _wait(tester);
    expect(find.byType(HomeTourLayer), findsNothing);
    expect(
      tester.widget<NumerTabBar>(find.byType(NumerTabBar)).currentIndex,
      1,
    );
    expect(find.text(_prompt), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('home_tour_due_v1_u1'), isTrue);
  });

  testWidgets('a notification that launched the app puts it off', (
    tester,
  ) async {
    NotificationTaps.instance.add(const NotificationPayload(routeTabHabits));
    await pump(tester);
    expect(find.byType(HomeTourLayer), findsNothing);
    expect(find.text(_prompt), findsOneWidget);
  });
}
