import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/account/widgets/own_avatar.dart';
import 'package:numer_app/features/account/widgets/streak/streak_badge.dart';
import 'package:numer_app/features/account/widgets/streak/streak_figure.dart';
import 'package:numer_app/features/account/widgets/streak/streak_scene.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/launch/entrance.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _State extends ChangeNotifier implements AppState {
  @override
  int streakCount = 7;

  @override
  String? get profileName => 'Aru';

  @override
  int? get profileAvatarIndex => null;

  @override
  int? get profileAvatarColorValue => null;

  @override
  Uint8List? get profileAvatarImage => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late StreakFlight flight;
  late SharedPreferences prefs;
  late ValueNotifier<DateTime?> openedDay;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    flight = StreakFlight();
    openedDay = ValueNotifier(DateTime(2026, 12, 26, 9));
    addTearDown(openedDay.dispose);
  });

  Future<_State> pump(
    WidgetTester tester, {
    int count = 7,
    EntranceController? entrance,
    bool reduceMotion = false,
    VoidCallback? onTap,
  }) async {
    addTearDown(flight.dispose);
    final state = _State()..streakCount = count;
    addTearDown(state.dispose);
    final app = ValueListenableBuilder(
      valueListenable: openedDay,
      builder: (context, day, child) =>
          StreakOpening(flight: flight, uid: 'u1', day: day, child: child!),
      child: Align(
        alignment: Alignment.topRight,
        child: GestureDetector(
          onTap: onTap,
          child: const StreakAvatar(
            size: 32,
            child: ColoredBox(
              color: Colors.green,
              child: SizedBox.square(dimension: 32),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppState>.value(value: state),
          Provider<StreakDays>(create: (_) => StreakDays(prefs)),
        ],
        child: MaterialApp(
          theme: NumerTheme.build(
            seed: Colors.indigo,
            brightness: Brightness.light,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(disableAnimations: reduceMotion),
            child: child!,
          ),
          home: entrance == null
              ? app
              : EntranceScope(controller: entrance, child: app),
        ),
      ),
    );
    await tester.pump();
    return state;
  }

  // the stars never rest, so nothing settles
  Future<void> wait(WidgetTester tester, int tenths) async {
    for (var i = 0; i < tenths; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  final scene = find.byType(StreakScene);
  Future<void> leave(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  testWidgets('the streak plays once a day and lands on the avatar', (
    tester,
  ) async {
    await pump(tester);
    expect(scene, findsOneWidget);
    expect(flight.isPlaying, isTrue);
    var hasLanded = false;
    flight.landed.then((_) => hasLanded = true);
    await wait(tester, 15);
    expect(hasLanded, isFalse);
    // the stars fly to the avatar of the page
    await wait(tester, 12);
    final flying = find.descendant(
      of: scene,
      matching: find.byType(StreakFigure),
    );
    final avatar = tester.getCenter(find.byType(StreakAvatar));
    if (flying.evaluate().isNotEmpty) {
      expect((tester.getCenter(flying) - avatar).distance, lessThan(200));
    }
    await wait(tester, 8);
    expect(scene, findsNothing);
    expect(hasLanded, isTrue);
    expect(find.text('7'), findsOneWidget);

    await leave(tester);
    flight = StreakFlight();
    await pump(tester);
    expect(scene, findsNothing);
    await leave(tester);
  });

  testWidgets('the avatar of the page is away while it flies', (tester) async {
    await pump(tester);
    await wait(tester, 5);
    expect(find.byType(StreakBadge), findsOneWidget);
    expect(find.byType(OwnAvatar), findsOneWidget);
    await wait(tester, 30);
    expect(find.byType(OwnAvatar), findsNothing);
    expect(find.byType(StreakBadge), findsOneWidget);
    await leave(tester);
  });

  testWidgets('a new day in an open app plays it again', (tester) async {
    final state = await pump(tester);
    await wait(tester, 40);
    state.streakCount = 8;
    openedDay.value = DateTime(2026, 12, 27, 8);
    await tester.pump();
    expect(scene, findsOneWidget);
    expect(tester.widget<StreakScene>(scene).story.before, 7);
    expect(tester.widget<StreakScene>(scene).story.count, 8);
    await wait(tester, 40);

    state.streakCount = 1;
    openedDay.value = DateTime(2026, 12, 29, 8);
    await tester.pump();
    expect(tester.widget<StreakScene>(scene).story.before, 0);
    expect(tester.widget<StreakScene>(scene).story.count, 1);
    await wait(tester, 40);
    expect(scene, findsNothing);
    await leave(tester);
  });

  testWidgets('a tap sends the stars to the avatar and reaches no page', (
    tester,
  ) async {
    var taps = 0;
    await pump(tester, onTap: () => taps++);
    await wait(tester, 3);
    await tester.tapAt(tester.getCenter(find.byType(StreakAvatar)));
    await wait(tester, 8);
    expect(scene, findsNothing);
    expect(taps, 0);
    await leave(tester);
  });

  testWidgets('it waits under the launch and covers home at once', (
    tester,
  ) async {
    final entrance = EntranceController(const Entrance(EntrancePhase.waiting));
    addTearDown(entrance.dispose);
    await pump(tester, entrance: entrance);
    expect(scene, findsNothing);
    entrance.value = const Entrance(EntrancePhase.playing);
    await tester.pump();
    expect(tester.widget<StreakScene>(scene).story.cover(0), 1);
    await wait(tester, 40);
    await leave(tester);
  });

  testWidgets('nothing plays without a streak', (tester) async {
    await pump(tester, count: 0);
    expect(scene, findsNothing);
    expect(flight.isPlaying, isFalse);
    await leave(tester);
  });

  testWidgets('nothing plays with reduce motion', (tester) async {
    await pump(tester, reduceMotion: true);
    expect(scene, findsNothing);
    expect(find.text('7'), findsOneWidget);
    // still stars let the page settle
    await tester.pumpAndSettle();
  });

  testWidgets('nothing plays over the tour of the first run', (tester) async {
    final entrance = EntranceController(const Entrance(EntrancePhase.waiting));
    addTearDown(entrance.dispose);
    await pump(tester, entrance: entrance, count: 1);
    entrance.value = const Entrance(EntrancePhase.playing, firstRun: true);
    await tester.pump();
    expect(scene, findsNothing);
    await leave(tester);
  });
}
