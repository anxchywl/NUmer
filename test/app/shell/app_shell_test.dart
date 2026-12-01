import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/shell/android_tab_bar.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/campus/campus.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:numer_app/features/home/home.dart';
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
    await pumpShell(
      tester,
      config,
      registry: [eventsModule],
      news: [event('event_open_day', title: 'Campus open day')],
    );

    final newsRow = find.text('Campus open day');
    await tester.ensureVisible(newsRow);
    await tester.tap(newsRow);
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
        of: find.byType(AndroidTabBar),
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
    final bar = tester.widget<AndroidTabBar>(find.byType(AndroidTabBar));
    expect(bar.currentIndex, 0);
    expect(bar.tabs, hasLength(4));
  });

  for (final (title, index) in [('Study', 2), ('Habits', 1)]) {
    testWidgets('the home $title row switches to its tab', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final config = AppConfigService(
        prefs: await SharedPreferences.getInstance(),
        fetch: () async => null,
        build: 10,
      );
      await pumpShell(tester, config);
      await tester.pump();

      await tester.tap(
        find.byWidgetPredicate((w) => w is NumerRow && w.title == title),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final bar = tester.widget<AndroidTabBar>(find.byType(AndroidTabBar));
      expect(bar.currentIndex, index);
      expect(find.byType(HomeScreen), findsNothing);
    });
  }
}
