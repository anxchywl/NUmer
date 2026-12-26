import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/navigation/tour_replay.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/core/notifications/notification_taps.dart';
import 'package:numer_app/app/tour/tour_layer.dart';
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
    expect(find.byType(TourLayer), findsOneWidget);
    expect(find.text(_prompt), findsNothing);

    await tester.tap(find.text('Finish'));
    await _wait(tester, 20);
    expect(find.byType(TourLayer), findsNothing);
    expect(find.text(_prompt), findsOneWidget);
  });

  testWidgets('finishing the tour keeps it closed on the next shell', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Finish'));
    await _wait(tester, 20);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('home_tour_done_v1_u1'), isTrue);
    await tester.pumpWidget(const SizedBox());
    await pumpShell(
      tester,
      AppConfigService(prefs: prefs, fetch: () async => null, build: 10),
      state: state,
    );
    await _wait(tester, 20);
    expect(find.byType(TourLayer), findsNothing);
  });

  testWidgets('it lies over the tab bar', (tester) async {
    await pump(tester);
    await tester.tapAt(
      tester.getCenter(
        find.descendant(
          of: find.byType(TourLayer),
          matching: find.byType(NumerTabBar),
        ),
      ),
    );
    await _wait(tester);
    expect(find.byType(TourLayer), findsOneWidget);
    expect(
      tester
          .widget<NumerTabBar>(
            find.descendant(
              of: find.byType(TourLayer),
              matching: find.byType(NumerTabBar),
            ),
          )
          .currentIndex,
      0,
    );
  });

  testWidgets('a tapped notification wins over it', (tester) async {
    await pump(tester);
    NotificationTaps.instance.add(const NotificationPayload(routeTabHabits));
    await _wait(tester);
    expect(find.byType(TourLayer), findsNothing);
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
    expect(find.byType(TourLayer), findsNothing);
    expect(find.text(_prompt), findsOneWidget);
  });

  testWidgets('the settings can play it again', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Finish'));
    await _wait(tester, 20);
    await tester.tapAt(const Offset(20, 20));
    await _wait(tester);
    tester.widget<NumerTabBar>(find.byType(NumerTabBar)).onTap(1);
    await _wait(tester);

    TourReplay.instance.ask();
    await _wait(tester);
    expect(find.byType(TourLayer), findsOneWidget);
    await tester.tap(find.text('Finish'));
    await _wait(tester, 20);
    expect(find.byType(TourLayer), findsNothing);
    expect(
      tester.widget<NumerTabBar>(find.byType(NumerTabBar)).currentIndex,
      0,
    );
  });
}
