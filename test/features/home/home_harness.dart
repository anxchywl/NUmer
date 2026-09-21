import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/home/grid/home_grid_controller.dart';
import 'package:numer_app/features/home/grid/home_tile_surface.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/features/news/news.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../gradus/grades_screen_fakes.dart';
import '../news/news_fakes.dart';
import 'home_fakes.dart';

void phoneSize(WidgetTester tester, [Size size = const Size(390, 844)]) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

// tiles sway for as long as home is edited, so nothing ever settles
Future<void> waitHome(WidgetTester tester, [int tenths = 10]) async {
  for (var i = 0; i < tenths; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

class HomeHarness {
  HomeHarness({FakeState? state, FakeSync? sync, FakeFeed? feed})
    : state = state ?? FakeState(),
      sync = sync ?? FakeSync(),
      feed = feed ?? FakeFeed(fetchedAt: DateTime.now());

  final FakeState state;
  final FakeSync sync;
  final FakeFeed feed;
  final auth = FakeAuth();
  final habits = FakeHabits();
  final session = CountingSession();
  late final UpcomingStore upcoming;
  final upcomingOpened = <UpcomingItem>[];
  final opened = <String>[];
  late final HomeLayoutStore layout;
  late HomeActions actions;
  DateTime Function() clock = DateTime.now;

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    TargetPlatform platform = TargetPlatform.android,
    double textScale = 1,
    Brightness brightness = Brightness.light,
    bool reduceMotion = false,
    bool hasGpa = true,
    Map<String, Object> stored = const {},
    HomeFaceBuilder? face,
    HomeFaceBuilder? preview,
    Widget Function(Widget home)? wrap,
  }) async {
    SharedPreferences.setMockInitialValues(stored);
    final prefs = await SharedPreferences.getInstance();
    upcoming = UpcomingStore(prefs, cancelNotification: (_) async {});
    layout = HomeLayoutStore(prefs);
    actions = _actions(hasGpa: hasGpa);
    final home = HomeScreen(
      actions: actions,
      faceBuilder: face ?? fakeFace,
      previewBuilder: preview ?? fakePreview,
      clock: () => clock(),
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppState>.value(value: state),
          ChangeNotifierProvider<SyncService>.value(value: sync),
          ChangeNotifierProvider<AuthController>.value(value: auth),
          ...gradeProviders(),
          ChangeNotifierProvider<HomeLayoutStore>.value(value: layout),
          Provider<HabitService>.value(value: habits),
          Provider<ModuleSession>.value(value: session),
          ChangeNotifierProvider<UpcomingStore>.value(value: upcoming),
          ChangeNotifierProvider<FeedRepository>.value(value: feed),
          // stars that never rest would never settle
          ChangeNotifierProvider<AvatarMotion>(
            create: (_) => AvatarMotion(prefs)..set(false),
          ),
        ],
        child: MaterialApp(
          theme: NumerTheme.build(
            seed: Colors.indigo,
            brightness: brightness,
          ).copyWith(platform: platform),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: reduceMotion,
            ),
            child: child!,
          ),
          home: wrap?.call(home) ?? home,
        ),
      ),
    );
  }

  HomeActions _actions({required bool hasGpa}) => HomeActions(
    openStudy: () => opened.add('study'),
    openHabits: () => opened.add('habits'),
    openGroups: () => opened.add('groups'),
    openGpa: hasGpa ? () => opened.add('gpa') : null,
    openableModules: const {'clavis'},
    openUpcoming: (_, item) {
      upcomingOpened.add(item);
      return true;
    },
    openInModule: (_, _) => false,
  );

  // a face that counts how often it is built
  final faceBuilds = <HomeWidgetKind, int>{};

  Widget fakeFace(HomeWidgetKind kind, HomeWidgetSize size) => Builder(
    builder: (context) {
      faceBuilds.update(kind, (n) => n + 1, ifAbsent: () => 1);
      return NumerPressable(
        style: NumerPressStyle.tile,
        onTap: () => opened.add(kind.name),
        child: Center(child: Text('${kind.name} ${size.name}')),
      );
    },
  );

  Widget fakePreview(HomeWidgetKind kind, HomeWidgetSize size) =>
      Center(child: Text('preview ${kind.name} ${size.name}'));

  HomeScreenState screen(WidgetTester tester) =>
      tester.state<HomeScreenState>(find.byType(HomeScreen));

  HomeGridController grid(WidgetTester tester) =>
      screen(tester).anchors.controller;

  Rect tile(WidgetTester tester, int id) =>
      screen(tester).anchors.tileRect(id)!;

  List<String> get kinds => [
    for (final tile in layout.tiles('u1')) tile.kind.name,
  ];
}
