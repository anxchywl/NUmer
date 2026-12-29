import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/modules/module_registry.dart';
import 'package:numer_app/core/config/app_config.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/campus/campus.dart';
import 'package:numer_app/features/campus/campus_panel.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeState extends ChangeNotifier implements AppState {
  @override
  int get streakCount => 0;

  @override
  String? get profileName => 'Aru';

  @override
  int? get profileAvatarIndex => null;

  @override
  int? get profileAvatarColorValue => null;

  @override
  Uint8List? get profileAvatarImage => null;

  @override
  ThemeMode get themeMode => ThemeMode.light;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _names = [
  'Events',
  'Marketplace',
  'Piano room',
  'Map',
  'Library',
  'Dining',
  'Shuttle',
  'Sports',
  'Laundry',
];

var _builds = 0;

ModuleDescriptor _module(String name) => ModuleDescriptor(
  id: name,
  title: (_) => name,
  subtitle: (_) => 'About ${name.toLowerCase()}',
  icon: Icons.map_outlined,
  section: ModuleSection.campus,
  flagId: name,
  builder: (_) {
    _builds++;
    return NumerModuleScaffold(title: name, body: const SizedBox());
  },
);

List<ModuleDescriptor> _modules(int count) => [
  for (final name in _names.take(count)) _module(name),
];

Future<void> _pump(
  WidgetTester tester,
  List<ModuleDescriptor> modules, {
  void Function(ModuleDescriptor)? onOpen,
  List<ModuleDescriptor> soon = const [],
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
  double textScale = 1,
}) {
  return tester.pumpWidget(
    ChangeNotifierProvider<AppState>(
      create: (_) => _FakeState(),
      child: MaterialApp(
        theme: NumerTheme.build(seed: Colors.indigo, brightness: brightness),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: CampusScreen(
          modules: modules,
          soon: soon,
          onOpen: onOpen ?? (_) {},
        ),
      ),
    ),
  );
}

List<String> _shown(WidgetTester tester) => [
  for (final panel in tester.widgetList<CampusPanel>(
    find.byType(CampusPanel, skipOffstage: false),
  ))
    panel.module.id,
];

Future<void> _search(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(TextField), query);
  await tester.pump();
}

void main() {
  setUp(() => _builds = 0);

  testWidgets('configured campus modules appear in registry order', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final flag = ModuleFlag(
      enabled: true,
      rollout: 0,
      allow: const ['u1'],
      minBuild: 0,
      baseUrl: Uri.https('127.0.0.1'),
    );
    await prefs.setString(
      'app_config_v1',
      AppConfig(
        minSupportedBuild: 0,
        modules: {'events': flag, 'clavis': flag, 'muto': flag},
      ).toJson(),
    );
    final config = AppConfigService(
      prefs: prefs,
      fetch: () async => null,
      build: 1,
    );
    addTearDown(config.dispose);

    await _pump(tester, visibleModules(ModuleSection.campus, config, 'u1'));

    expect(_shown(tester), ['events', 'muto', 'clavis']);
  });

  testWidgets('no modules shows the header only', (tester) async {
    await _pump(tester, const []);

    expect(find.text('Campus'), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(find.byType(CampusPanel), findsNothing);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('No matches.'), findsNothing);
  });

  testWidgets('a module is a panel that opens without being built', (
    tester,
  ) async {
    final modules = _modules(1);
    final opened = <ModuleDescriptor>[];
    await _pump(tester, modules, onOpen: opened.add);

    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Coming soon'), findsOneWidget);

    await tester.tap(find.text('Events'));
    await tester.pump();

    expect(opened, [modules.single]);
    expect(_builds, 0);
  });

  testWidgets('eight modules have no search field', (tester) async {
    await _pump(tester, _modules(8));

    expect(find.byType(TextField), findsNothing);
    expect(_shown(tester), _names.take(8));
  });

  testWidgets('typing a title filters to its panel', (tester) async {
    await _pump(tester, _modules(9));

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.byTooltip('Clear'), findsNothing);

    await _search(tester, 'piano ROOM');

    expect(_shown(tester), ['Piano room']);
  });

  testWidgets('a subtitle matches and the registry order stays', (
    tester,
  ) async {
    await _pump(tester, _modules(9));

    await _search(tester, 'about l');

    expect(_shown(tester), ['Library', 'Laundry']);
  });

  testWidgets('the search matches the localized text in any case', (
    tester,
  ) async {
    final localized = ModuleDescriptor(
      id: 'localized',
      title: (l10n) => l10n.navStudy,
      subtitle: (_) => '',
      icon: Icons.map_outlined,
      section: ModuleSection.campus,
      flagId: 'localized',
      builder: (_) => const NumerModuleScaffold(title: '', body: SizedBox()),
    );
    await _pump(tester, [
      ..._modules(8),
      localized,
    ], locale: const Locale('ru'));

    await _search(tester, 'УЧЁ');

    expect(_shown(tester), ['localized']);
  });

  testWidgets('no match replaces the panels and clearing restores it', (
    tester,
  ) async {
    await _pump(tester, _modules(9));

    await _search(tester, 'zzz');

    expect(find.text('No matches.'), findsOneWidget);
    expect(find.byType(CampusPanel), findsNothing);
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.byTooltip('Clear'));
    await tester.pump();

    expect(_shown(tester), _names);
    expect(find.text('No matches.'), findsNothing);
    expect(find.byTooltip('Clear'), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
  });

  testWidgets('losing the field stops the filtering', (tester) async {
    await _pump(tester, _modules(9));
    await _search(tester, 'zzz');

    await _pump(tester, _modules(8));

    expect(find.byType(TextField), findsNothing);
    expect(_shown(tester), _names.take(8));
  });

  testWidgets('the search field is filled and 56 high', (tester) async {
    await _pump(tester, _modules(9));

    final field = find.byType(TextField);
    expect(tester.getSize(field).height, 56);
    final decoration = tester
        .widget<InputDecorator>(find.byType(InputDecorator))
        .decoration;
    expect(decoration.filled, isTrue);
    expect(decoration.enabledBorder!.borderSide, BorderSide.none);

    await _search(tester, 'map');

    expect(tester.getSize(field).height, 56);
  });

  for (final brightness in Brightness.values) {
    for (final language in ['en', 'ru', 'kk']) {
      testWidgets(
        'search holds at text scale 1.3, $language ${brightness.name}',
        (tester) async {
          tester.view.physicalSize = const Size(320, 640);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await _pump(
            tester,
            _modules(9),
            locale: Locale(language),
            brightness: brightness,
            textScale: 1.3,
          );

          await _search(tester, 'zzz');

          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'a module nobody opened shows a sample in the theme and language',
    (tester) async {
      await _pump(
        tester,
        [moduleRegistry.firstWhere((module) => module.id == 'events')],
        locale: const Locale('ru'),
        brightness: Brightness.dark,
      );
      await tester.pump();
      final image = tester.widget<Image>(find.byType(Image).first).image;
      expect(
        (image as AssetImage).assetName,
        'assets/campus/events_dark_ru.webp',
      );
    },
  );

  testWidgets('an announced module stands last and cannot be opened', (
    tester,
  ) async {
    final opened = <ModuleDescriptor>[];
    final modules = _modules(1);
    await _pump(
      tester,
      modules,
      onOpen: opened.add,
      soon: announcedModules(modules),
    );

    expect(_shown(tester), ['Events', 'clavis']);
    expect(find.text('Coming soon'), findsOneWidget);
    expect(find.byType(CampusSoonPanel), findsNothing);
    await tester.tap(find.text('Piano room'), warnIfMissed: false);
    await tester.pump();
    expect(opened, isEmpty);
  });
}
