import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/shell/android_tab_bar.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/notifications/notification_taps.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'shell_fakes.dart';

class _ReflectionState extends FakeShellState {
  final _pending = <({String sessionId, int duration})>[];

  void finishSession() {
    _pending.add((sessionId: 'session', duration: 60));
    notifyListeners();
  }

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

class _PomodoroState extends FakeShellState {
  @override
  String? get activeSessionKind => 'pomodoro';

  @override
  String? get activeSessionCourseId => 'course';
}

final _module = ModuleDescriptor(
  id: 'map',
  title: (_) => 'Map',
  subtitle: (_) => 'Rooms',
  icon: Icons.map_outlined,
  section: ModuleSection.campus,
  flagId: 'map',
  builder: (_) => const NumerModuleScaffold(title: 'Map', body: SizedBox()),
);

Future<AppConfigService> _config() async {
  SharedPreferences.setMockInitialValues({});
  final config = AppConfigService(
    prefs: await SharedPreferences.getInstance(),
    fetch: () async => {
      'modules': {
        'map': {
          'enabled': true,
          'allow': ['u1'],
        },
      },
    },
    build: 10,
  );
  await config.refresh();
  return config;
}

int _currentTab(WidgetTester tester) =>
    tester.widget<AndroidTabBar>(find.byType(AndroidTabBar)).currentIndex;

void main() {
  tearDown(NotificationTaps.instance.clear);

  testWidgets('a tap waiting for the shell is routed after its first frame', (
    tester,
  ) async {
    NotificationTaps.instance.add(const NotificationPayload(routeTabStudy));

    await pumpShell(tester, await _config());
    await tester.pump(const Duration(seconds: 1));

    expect(_currentTab(tester), 2);
    expect(NotificationTaps.instance.take(), isNull);
  });

  testWidgets('a tap on a mounted shell is routed at once', (tester) async {
    await pumpShell(tester, await _config(), registry: [_module]);
    await tester.pump();
    expect(_currentTab(tester), 0);

    NotificationTaps.instance.add(NotificationPayload(moduleRoute('map')));
    await tester.pumpAndSettle();

    final module = tester.element(find.byType(NumerModuleScaffold));
    expect(ModalRoute.of(module)?.settings.name, '/module/map');
  });

  testWidgets('another account\'s tap goes home instead', (tester) async {
    await pumpShell(tester, await _config(), registry: [_module]);
    await tester.pump();
    NotificationTaps.instance.add(const NotificationPayload(routeTabStudy));
    await tester.pump(const Duration(seconds: 1));
    expect(_currentTab(tester), 2);

    NotificationTaps.instance.add(
      NotificationPayload(moduleRoute('map'), const {'uid': 'someone-else'}),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NumerModuleScaffold), findsNothing);
    expect(_currentTab(tester), 0);
  });

  testWidgets('a tap naming the signed in account opens its screen', (
    tester,
  ) async {
    await pumpShell(tester, await _config(), registry: [_module]);
    await tester.pump();

    NotificationTaps.instance.add(
      NotificationPayload(moduleRoute('map'), const {'uid': 'u1'}),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NumerModuleScaffold), findsOneWidget);
  });

  testWidgets('a tap waits until the reflection sheet closes', (tester) async {
    final state = _ReflectionState();
    await pumpShell(tester, await _config(), registry: [_module], state: state);
    await tester.pump();
    state.finishSession();
    await tester.pumpAndSettle();
    expect(find.byType(ReflectionBottomSheet), findsOneWidget);

    NotificationTaps.instance.add(NotificationPayload(moduleRoute('map')));
    await tester.pumpAndSettle();

    expect(find.byType(ReflectionBottomSheet), findsOneWidget);
    expect(find.byType(NumerModuleScaffold), findsNothing);
    expect(state.pendingReflections, hasLength(1));

    Navigator.of(tester.element(find.byType(ReflectionBottomSheet))).pop();
    await tester.pumpAndSettle();

    expect(find.byType(ReflectionBottomSheet), findsNothing);
    expect(find.byType(NumerModuleScaffold), findsOneWidget);
  });

  testWidgets('a running pomodoro does not cover the tapped screen', (
    tester,
  ) async {
    NotificationTaps.instance.add(NotificationPayload(moduleRoute('map')));

    await pumpShell(
      tester,
      await _config(),
      registry: [_module],
      state: _PomodoroState(),
    );
    await tester.pumpAndSettle();

    final module = tester.element(find.byType(NumerModuleScaffold));
    expect(ModalRoute.of(module)?.isCurrent, isTrue);
  });
}
