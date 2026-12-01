import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/shell/notification_routing.dart';
import 'package:numer_app/app/shell/shell_tabs.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Routes extends NavigatorObserver {
  final names = <String?>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    names.add(route.settings.name);
  }
}

ShellTab _tab(ShellDestination destination) => ShellTab(
  destination: destination,
  label: destination.name,
  icon: Icons.circle_outlined,
  selectedIcon: Icons.circle,
  builder: (_) => const SizedBox(),
);

ModuleDescriptor _module(String id, ModuleSection section) => ModuleDescriptor(
  id: id,
  title: (_) => id,
  subtitle: (_) => id,
  icon: Icons.circle_outlined,
  section: section,
  flagId: id,
  builder: (_) => NumerModuleScaffold(title: id, body: const SizedBox()),
);

final _clavis = _module('clavis', ModuleSection.campus);
final _gradus = _module('gradus', ModuleSection.study);
final _registry = [_gradus, eventsModule, _clavis];

void main() {
  late _Routes routes;
  late List<ShellDestination> selected;
  late BuildContext shell;
  late List<ShellDestination> bar;
  late List<ModuleDescriptor> visible;

  setUp(() {
    routes = _Routes();
    selected = [];
    bar = ShellDestination.values;
    visible = _registry;
  });

  Future<void> pumpShell(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ModuleSession>(
            create: (_) => ModuleSession(
              idToken: ({bool forceRefresh = false}) async =>
                  throw StateError('no account'),
              currentUid: () => null,
              signOut: () async {},
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => AppConfigService(
              prefs: prefs,
              fetch: () async => null,
              build: 1,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                UpcomingStore(prefs, cancelNotification: (_) async {}),
          ),
        ],
        child: MaterialApp(
          theme: NumerTheme.build(
            seed: Colors.indigo,
            brightness: Brightness.light,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          navigatorObservers: [routes],
          home: Builder(
            builder: (context) {
              shell = context;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }

  bool route(String name, [Map<String, String> args = const {}]) =>
      routeNotification(
        shell,
        NotificationPayload(name, args),
        tabs: [for (final destination in bar) _tab(destination)],
        select: selected.add,
        visible: visible,
        registry: _registry,
      );

  Future<void> push(WidgetTester tester, String name) async {
    Navigator.of(shell).push(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: name),
        builder: (_) => const Scaffold(),
      ),
    );
    await tester.pumpAndSettle();
  }

  NavigatorState navigator() => Navigator.of(shell);

  for (final (name, destination) in [
    (routeTabHome, ShellDestination.home),
    (routeTabHabits, ShellDestination.habits),
    (routeTabStudy, ShellDestination.study),
    (routeTabGroups, ShellDestination.groups),
    (routeTabCampus, ShellDestination.campus),
  ]) {
    testWidgets('$name pops to the shell and selects its tab', (tester) async {
      await pumpShell(tester);
      await push(tester, '/pushed');

      expect(route(name), isTrue);
      await tester.pumpAndSettle();

      expect(selected, [destination]);
      expect(navigator().canPop(), isFalse);
    });
  }

  testWidgets('campus without a campus tab selects home', (tester) async {
    bar = [ShellDestination.home, ShellDestination.study];
    await pumpShell(tester);

    route(routeTabCampus);

    expect(selected, [ShellDestination.home]);
  });

  testWidgets('a visible module is pushed above the shell', (tester) async {
    await pumpShell(tester);
    await push(tester, '/pushed');

    expect(route('/module/clavis'), isTrue);
    await tester.pumpAndSettle();

    expect(routes.names, ['/', '/pushed', '/module/clavis']);
    expect(selected, isEmpty);
    navigator().pop();
    await tester.pumpAndSettle();
    expect(navigator().canPop(), isFalse);
  });

  testWidgets('a module already on top is not pushed again', (tester) async {
    await pumpShell(tester);
    route('/module/clavis');
    await tester.pumpAndSettle();

    expect(route('/module/clavis'), isTrue);
    await tester.pumpAndSettle();

    expect(routes.names, ['/', '/module/clavis']);
  });

  for (final (name, tabs, destination) in [
    ('/module/clavis', ShellDestination.values, ShellDestination.campus),
    (
      '/module/clavis',
      [ShellDestination.home, ShellDestination.study],
      ShellDestination.home,
    ),
    ('/module/gradus', ShellDestination.values, ShellDestination.study),
    ('/module/unknown', ShellDestination.values, ShellDestination.home),
  ]) {
    testWidgets('hidden $name selects ${destination.name}', (tester) async {
      bar = tabs;
      visible = [];
      await pumpShell(tester);
      await push(tester, '/pushed');

      expect(route(name), isTrue);
      await tester.pumpAndSettle();

      expect(selected, [destination]);
      expect(routes.names, ['/', '/pushed']);
      expect(navigator().canPop(), isFalse);
    });
  }

  testWidgets('an event token opens the event in events', (tester) async {
    await pumpShell(tester);

    expect(route('/module/events', {'eventToken': 'open_day'}), isTrue);
    await tester.pumpAndSettle();

    expect(routes.names, ['/', '/module/events']);
    final scaffold = find.byType(NumerModuleScaffold);
    expect(ModalRoute.of(tester.element(scaffold))?.isCurrent, isTrue);
  });

  for (final (name, open) in <(String, Map<String, String>)>[
    ('events without an event', {}),
    ('another event', {'eventToken': 'concert'}),
  ]) {
    testWidgets('an event tap replaces $name on top', (tester) async {
      await pumpShell(tester);
      route('/module/events', open);
      await tester.pumpAndSettle();

      route('/module/events', {'eventToken': 'open_day'});
      await tester.pumpAndSettle();

      expect(routes.names, ['/', '/module/events', '/module/events']);
      navigator().pop();
      await tester.pumpAndSettle();
      expect(navigator().canPop(), isFalse);
    });
  }

  testWidgets('a tap for the event on top pushes nothing', (tester) async {
    await pumpShell(tester);
    route('/module/events', {'eventToken': 'open_day'});
    await tester.pumpAndSettle();

    route('/module/events', {'eventToken': 'open_day'});
    await tester.pumpAndSettle();

    expect(routes.names, ['/', '/module/events']);
  });

  testWidgets('an unknown route does nothing', (tester) async {
    await pumpShell(tester);
    await push(tester, '/pushed');

    expect(route('/settings'), isFalse);
    await tester.pumpAndSettle();

    expect(selected, isEmpty);
    expect(navigator().canPop(), isTrue);
  });
}
