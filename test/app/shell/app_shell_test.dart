import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/campus/campus.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/shared/widgets/tab_bar_clearance.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/news/news_fakes.dart' show event;
import 'shell_fakes.dart';

final _module = ModuleDescriptor(
  id: 'map',
  title: (_) => 'Map',
  subtitle: (_) => 'Rooms',
  icon: Icons.map_outlined,
  section: ModuleSection.campus,
  flagId: 'map',
  builder: (_) => const NumerModuleScaffold(title: 'Map', body: SizedBox()),
);

void main() {
  testWidgets('a home news event opens the visible events module', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final config = AppConfigService(
      prefs: await SharedPreferences.getInstance(),
      fetch: () async => {
        'modules': {
          'events': {
            'enabled': true,
            'allow': ['u1'],
            'baseUrl': 'https://127.0.0.1',
          },
        },
      },
      build: 10,
    );
    await config.refresh();
    await pumpShell(tester, config, registry: [eventsModule]);

    final home = find.byType(HomeScreen);
    final opened = tester
        .widget<HomeScreen>(home)
        .actions
        .openInModule(
          tester.element(home),
          event('event_open_day', title: 'Campus open day'),
        );
    expect(opened, isTrue);
    await tester.pumpAndSettle();

    final module = tester.element(find.byType(NumerModuleScaffold));
    expect(ModalRoute.settingsOf(module)?.name, '/module/events');
  });

  testWidgets('losing the selected campus tab returns to home', (tester) async {
    var enabled = true;
    SharedPreferences.setMockInitialValues({});
    final config = AppConfigService(
      prefs: await SharedPreferences.getInstance(),
      fetch: () async => {
        'modules': {
          'map': {
            'enabled': enabled,
            'allow': ['u1'],
          },
        },
      },
      build: 10,
    );
    await config.refresh();
    await pumpShell(tester, config, registry: [_module]);
    await tester.tap(
      find.descendant(
        of: find.byType(NumerTabBar),
        matching: find.text('Campus'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CampusScreen), findsOneWidget);

    enabled = false;
    await config.refresh(force: true);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(CampusScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    final bar = tester.widget<NumerTabBar>(find.byType(NumerTabBar));
    expect(bar.currentIndex, 0);
    expect(bar.items, hasLength(4));
  });

  for (final (name, index, open) in <(String, int, void Function(HomeActions))>[
    ('habits', 1, (actions) => actions.openHabits()),
    ('study', 2, (actions) => actions.openStudy()),
    ('groups', 3, (actions) => actions.openGroups()),
  ]) {
    testWidgets('a home widget opens the $name tab', (tester) async {
      await pumpShell(tester, await _plainConfig());
      await tester.pump();

      open(tester.widget<HomeScreen>(find.byType(HomeScreen)).actions);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final bar = tester.widget<NumerTabBar>(find.byType(NumerTabBar));
      expect(bar.currentIndex, index);
      expect(find.byType(HomeScreen), findsNothing);
    });
  }

  testWidgets('home opens gpa only while grades are visible', (tester) async {
    var enabled = false;
    SharedPreferences.setMockInitialValues({});
    final config = AppConfigService(
      prefs: await SharedPreferences.getInstance(),
      fetch: () async => {
        'modules': {
          'gradus': {
            'enabled': enabled,
            'allow': ['u1'],
          },
        },
      },
      build: 10,
    );
    await config.refresh();
    await pumpShell(tester, config, registry: const []);
    HomeActions actions() =>
        tester.widget<HomeScreen>(find.byType(HomeScreen)).actions;
    expect(actions().openGpa, isNull);

    enabled = true;
    await config.refresh(force: true);
    await tester.pump();
    expect(actions().openGpa, isNotNull);

    actions().openGpa!();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final bar = tester.widget<NumerTabBar>(find.byType(NumerTabBar));
    expect(bar.currentIndex, 2);
  });

  testWidgets('a tab opens at once with a fade and no page is swiped', (
    tester,
  ) async {
    await pumpShell(tester, await _plainConfig());
    await tester.pump();
    int current() =>
        tester.widget<NumerTabBar>(find.byType(NumerTabBar)).currentIndex;
    double shown() => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.byType(PageView),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;

    await tester.fling(find.byType(PageView), const Offset(-500, 0), 2000);
    await tester.pump(const Duration(seconds: 1));
    expect(current(), 0);
    expect(shown(), 1);

    await tester.tap(find.text('Habits').last);
    await tester.pump();
    expect(current(), 1);
    expect(tester.getTopLeft(find.byType(HabitsScreen)).dx, 0);
    expect(shown(), lessThan(1));
    await tester.pump(const Duration(milliseconds: 200));
    expect(shown(), 1);
  });

  testWidgets('pages keep the raw safe area under the floating bar', (
    tester,
  ) async {
    _setInsets(tester, bottom: 34);
    await pumpShell(tester, await _plainConfig());
    await tester.pump();

    final page = tester.element(find.byType(HomeScreen));
    expect(MediaQuery.paddingOf(page).bottom, 34);
    expect(tabBarClearance(page), 24 + 64 + 12);
    expect(tester.getSize(find.byType(PageView)).height, 844);
  });

  testWidgets('a toast sits above the bar, then above the keyboard', (
    tester,
  ) async {
    _setInsets(tester, bottom: 34);
    await pumpShell(tester, await _plainConfig());
    await tester.pump();
    showNumerMessage(tester.element(find.byType(HomeScreen)), 'Saved');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final toast = find.descendant(
      of: find.byType(SnackBar),
      matching: find.byType(Material),
    );
    expect(tester.getRect(toast.first).bottom, 844 - 104);

    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    await tester.pump();
    expect(tester.getRect(toast.first).bottom, 844 - 336 - 16);
    // the bar does not ride up on the keyboard
    expect(tester.getRect(find.byType(BackdropFilter)).bottom, 844 - 24);
    expect(tester.getSize(find.byType(PageView)).height, 844 - 336);
  });
}

Future<AppConfigService> _plainConfig() async {
  SharedPreferences.setMockInitialValues({});
  return AppConfigService(
    prefs: await SharedPreferences.getInstance(),
    fetch: () async => null,
    build: 10,
  );
}

void _setInsets(WidgetTester tester, {required double bottom}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  tester.view.padding = FakeViewPadding(top: 47, bottom: bottom);
  tester.view.viewPadding = FakeViewPadding(top: 47, bottom: bottom);
  addTearDown(tester.view.reset);
}
