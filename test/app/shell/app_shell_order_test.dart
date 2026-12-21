import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/shell/app_shell.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/navigation/tab_order.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/notifications/notification_permission.dart';
import 'package:numer_app/core/notifications/notification_taps.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/features/study/study.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../core/notifications/permission_fakes.dart';
import 'shell_fakes.dart';

class _PromptState extends FakeShellState {
  @override
  bool get sessionNotificationsEnabled => true;
  @override
  bool get allowNudges => false;
}

Future<void> _pump(
  WidgetTester tester, {
  List<String> order = const [],
  List<String> hidden = const [],
  bool asks = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'tab_order_v1': order,
    'tab_hidden_v1': hidden,
  });
  await pumpShell(
    tester,
    AppConfigService(
      prefs: await SharedPreferences.getInstance(),
      fetch: () async => null,
      build: 10,
    ),
    state: asks ? _PromptState() : null,
    permission: asks
        ? NotificationPermission(
            messaging: PermissionMessaging(AuthorizationStatus.notDetermined),
            platform: TargetPlatform.iOS,
          )
        : null,
  );
  await _wait(tester);
}

Future<void> _wait(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

NumerTabBar _bar(WidgetTester tester) =>
    tester.widget(find.byType(NumerTabBar, skipOffstage: false));

List<String> _labels(WidgetTester tester) => [
  for (final item in _bar(tester).items) item.label,
];

void main() {
  setUp(() => NotificationTaps.instance.take());

  testWidgets('the bar follows the chosen order and opens its first tab', (
    tester,
  ) async {
    await _pump(
      tester,
      order: ['study', 'home', 'groups', 'habits'],
      hidden: ['habits'],
    );
    expect(_labels(tester), ['Study', 'Home', 'Groups']);
    expect(find.byType(StudyScreen), findsOneWidget);
  });

  testWidgets('the open tab stays open while the order changes', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('Study').last);
    await _wait(tester);
    final screen = tester.state(find.byType(StudyScreen));

    final order = tester.element(find.byType(AppShell)).read<TabOrder>();
    await order.set(['study', 'home', 'habits', 'groups'], const []);
    await _wait(tester);
    expect(_bar(tester).currentIndex, 0);
    expect(tester.state(find.byType(StudyScreen)), same(screen));

    await order.set(['home', 'habits', 'groups'], ['study']);
    await _wait(tester);
    expect(_labels(tester), ['Home', 'Habits', 'Groups']);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(StudyScreen), findsNothing);
  });

  testWidgets('home in another place still knows it is in front', (
    tester,
  ) async {
    await _pump(tester, order: ['study', 'habits', 'home', 'groups']);
    final bar = find.byType(NumerTabBar);
    await tester.tap(find.descendant(of: bar, matching: find.text('Home')));
    await _wait(tester);
    final home = tester.state<HomeScreenState>(find.byType(HomeScreen));
    home.grid.enterEdit();
    await _wait(tester);
    expect(home.grid.isEditing, isTrue);
    await tester.tap(find.descendant(of: bar, matching: find.text('Groups')));
    await tester.pump();
    await _wait(tester);
    expect(home.grid.isEditing, isFalse);
  });

  testWidgets('a hidden tab opens over the others with a way back', (
    tester,
  ) async {
    await _pump(tester, hidden: ['habits']);
    tester.widget<HomeScreen>(find.byType(HomeScreen)).actions.openHabits();
    await _wait(tester);
    expect(find.byType(HabitsScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await _wait(tester);
    expect(find.byType(HabitsScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('a notification still reaches a hidden tab', (tester) async {
    await _pump(tester, hidden: ['habits']);
    NotificationTaps.instance.add(const NotificationPayload(routeTabHabits));
    await _wait(tester);
    expect(find.byType(HabitsScreen), findsOneWidget);
  });

  testWidgets('the prompts of the start do not wait for a hidden home', (
    tester,
  ) async {
    await _pump(tester, hidden: ['home'], asks: true);
    expect(find.text('Turn on notifications?'), findsOneWidget);
  });
}
