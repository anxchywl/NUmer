import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/tour/liquid/tour_painter.dart';
import 'package:numer_app/app/tour/stage/sample_state.dart';
import 'package:numer_app/app/tour/stage/tour_stage.dart';
import 'package:numer_app/app/tour/tour_arrival.dart';
import 'package:provider/provider.dart';
import 'package:numer_app/app/modules/module_registry.dart';
import 'package:numer_app/app/tour/tour_guide.dart';
import 'package:numer_app/app/tour/tour_layer.dart';
import 'package:numer_app/app/tour/tour_stop.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/features/muto/muto.dart';
import 'package:numer_app/features/rooms/rooms.dart';
import 'package:numer_app/features/rooms/rooms_day_grid.dart';
import 'package:numer_app/features/schedule/schedule.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:numer_app/features/study/study.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:piano_room_feature/piano_room_feature.dart';
import 'package:muto_feature/muto_feature.dart';
import 'package:events_feature/app.dart';

final _back = find.byKey(const ValueKey('tour-back'));
final _next = find.byKey(const ValueKey('tour-next'));
final _finish = find.byKey(const ValueKey('tour-finish'));

const _screens = [
  HomeScreen,
  HabitsScreen,
  StudyScreen,
  GroupsScreen,
  EventsFeature,
  MutoFeature,
  PianoRoomFeature,
  RoomsScreen,
  ScheduleScreen,
  SettingsScreen,
];

Future<void> _frames(WidgetTester tester, [int count = 10]) async {
  for (var frame = 0; frame < count; frame++) {
    if (frame % 6 == 0) {
      await tester.runAsync(() async => Future<void>.delayed(Duration.zero));
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _mount(
  WidgetTester tester, {
  String language = 'en',
  Brightness brightness = Brightness.light,
  bool compact = false,
  int frames = 10,
  bool autoplay = false,
  bool campus = true,
  AppState? own,
  List<ModuleDescriptor> modules = moduleRegistry,
  VoidCallback? onFinished,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = compact
      ? const Size(320, 568)
      : const Size(402, 874);
  await tester.runAsync(() async {
    await Future.wait([
      rootBundle.loadString('assets/schedule/classes.json'),
      rootBundle.loadString('assets/schedule/requirements.json'),
      rootBundle.loadString('assets/rooms/schedule.json'),
    ]);
  });
  const accent = Color(0xFF725084);
  await tester.pumpWidget(
    MaterialApp(
      theme: NumerTheme.build(seed: accent, brightness: brightness),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: Locale(language),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(compact ? 1.6 : 1),
          disableAnimations: compact,
        ),
        child: child!,
      ),
      home: Scaffold(
        body: TourLayer(
          key: UniqueKey(),
          accent: accent,
          own: own,
          modules: campus ? modules : const [],
          autoplay: autoplay,
          onFinished: onFinished ?? () {},
        ),
      ),
    ),
  );
  await _frames(tester, frames);
}

class _Pictured extends AppState {
  @override
  int? get profileAvatarIndex => 4242;
}

TourGuide _guide(WidgetTester tester) =>
    tester.widget(find.byType(TourGuide).hitTestable());

int _step(WidgetTester tester) => _guide(tester).step;

Future<void> _until(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
    await _frames(tester, 1);
  }
  expect(finder, findsWidgets);
}

// a step waits for its screen to rest, so the time it takes is not fixed
Future<void> _go(WidgetTester tester, Finder arrow, int step) async {
  await tester.tap(arrow);
  for (var i = 0; i < 40 && _step(tester) != step; i++) {
    await _frames(tester, 1);
  }
  expect(_step(tester), step);
  await _frames(tester, 6);
}

Future<void> _ended(WidgetTester tester, bool Function() isOver) async {
  for (var i = 0; i < 1500 && !isOver(); i++) {
    await _frames(tester, 1);
  }
  await _frames(tester, 6);
}

void main() {
  setUp(
    () => PackageInfo.setMockInitialValues(
      appName: 'NUmer',
      packageName: 'numer',
      version: '2.0.0',
      buildNumber: '1',
      buildSignature: '',
    ),
  );

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.clearAllTestValues();
  });

  for (final language in ['en', 'ru', 'kk']) {
    for (final theme in Brightness.values) {
      testWidgets('all real screens in $language/$theme at 320×568 and 1.6', (
        tester,
      ) async {
        addTearDown(tester.view.reset);
        await _mount(
          tester,
          language: language,
          brightness: theme,
          compact: true,
        );
        for (final (index, screen) in _screens.indexed) {
          expect(_step(tester), index);
          expect(
            find.byWidgetPredicate(
              (widget) =>
                  widget.runtimeType == screen ||
                  screen == EventsFeature && widget is EventsFeature,
            ),
            findsOneWidget,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'step $index in $language',
          );
          if (index < _screens.length - 1) {
            await _go(tester, _next, index + 1);
          }
        }
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('arrows work both ways through modules and rapid taps settle', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await _mount(tester, compact: true);
    for (var index = 1; index < _screens.length; index++) {
      await _go(tester, _next, index);
    }
    for (var index = _screens.length - 2; index >= 0; index--) {
      await _go(tester, _back, index);
    }
    for (var i = 0; i < 20; i++) {
      await tester.tap(i % 3 == 0 ? _back : _next);
    }
    await _frames(tester, 30);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the student wears the picture of the account', (tester) async {
    await _mount(tester, own: TourState(Colors.teal, own: _Pictured()));
    Finder faces() => find.byWidgetPredicate(
      (widget) => widget is UniversalAvatar && widget.avatarIndex == 4242,
    );
    expect(faces(), findsWidgets);
    for (var i = 1; i < 4; i++) {
      await _go(tester, _next, i);
    }
    await _frames(tester, 6);
    expect(
      find.descendant(of: find.byType(GroupsScreen), matching: faces()),
      findsWidgets,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the own page darkens before the sample one takes over', (
    tester,
  ) async {
    await _mount(tester, frames: 0);
    double shown(Finder of) => tester
        .widget<FadeTransition>(
          find
              .descendant(
                of: find.ancestor(of: of, matching: find.byType(TourArrival)),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;
    final veil = find.byType(TourVeil);
    final sample = find.byType(TourStage);
    expect((shown(veil), shown(sample)), (0, 0));

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 240));
    expect(shown(veil), inExclusiveRange(0.2, 0.9));
    expect(shown(sample), 0);

    await tester.pump(const Duration(milliseconds: 660));
    expect((shown(veil), shown(sample)), (1, 1));
    await _frames(tester, 20);
  });

  for (final stop in TourStop.values) {
    testWidgets('finish from ${stop.name}', (tester) async {
      addTearDown(tester.view.reset);
      var finished = 0;
      await _mount(tester, compact: true, onFinished: () => finished++);
      for (var index = 0; index < stop.index; index++) {
        await _go(tester, _next, index + 1);
      }
      await tester.tap(_finish);
      await _frames(tester, 20);
      expect(finished, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets(
    'autoplay skips the modules when the account has no visible modules',
    (tester) async {
      addTearDown(tester.view.reset);
      var finished = 0;
      await _mount(
        tester,
        campus: false,
        compact: true,
        autoplay: true,
        onFinished: () => finished++,
      );
      expect(
        tester.widget<TourGuide>(find.byType(TourGuide).hitTestable()).count,
        5,
      );
      await _ended(tester, () => finished > 0);
      expect(finished, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final compact in [false, true]) {
    testWidgets(
      'a widget is moved, resized and another added, compact $compact',
      (tester) async {
        addTearDown(tester.view.reset);
        final touches = <NumerTouch>[];
        final player = NumerFeedback.player;
        NumerFeedback.player = touches.add;
        addTearDown(() => NumerFeedback.player = player);
        await _mount(tester, compact: compact);
        final home = tester.state<HomeScreenState>(find.byType(HomeScreen));
        List<HomeWidgetKind> kinds() => [
          for (final tile in home.grid.tiles.take(2)) tile.kind,
        ];
        expect(kinds(), [HomeWidgetKind.today, HomeWidgetKind.habits]);

        var wasEditing = false;
        for (var i = 0; i < 400 && (!wasEditing || home.grid.isEditing); i++) {
          await _frames(tester, 1);
          wasEditing |= home.grid.isEditing;
        }

        expect(wasEditing, isTrue);
        expect(kinds(), [HomeWidgetKind.habits, HomeWidgetKind.today]);
        expect(home.grid.isEditing, isFalse);
        expect(
          [for (final tile in home.grid.tiles) (tile.kind, tile.size)],
          containsAll([
            (HomeWidgetKind.habits, HomeWidgetSize.medium),
            (HomeWidgetKind.gpa, HomeWidgetSize.small),
          ]),
        );
        expect(home.grid.tiles, hasLength(5));
        expect(_step(tester), 0);
        expect(touches, isEmpty);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets('the real habit ring fills through a scripted tap', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await _mount(tester, compact: true);
    await _go(tester, _next, 1);
    final stage = tester.element(find.byType(HabitsScreen));
    final habits = stage.read<HabitService>();
    bool done = false;
    final subscription = habits.habitsStream(tourUid).listen((value) {
      done = value.first.last7.containsKey(dateKey(DateTime.now()));
    });
    await tester.pump();
    expect(done, isFalse);
    await _frames(tester, 27);
    expect(done, isTrue);
    unawaited(subscription.cancel());
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'the real builder opens, offers a different slot and moves the class',
    (tester) async {
      addTearDown(tester.view.reset);
      await _mount(tester, modules: [scheduleModule]);
      for (var i = 0; i < 4; i++) {
        await _go(tester, _next, i + 1);
      }
      expect(
        find.byKey(const ValueKey<Object>((tourMath, 'R', 0))),
        findsOneWidget,
      );
      final choices = find.byWidgetPredicate((widget) {
        final key = widget.key;
        return key is ValueKey &&
            switch (key.value) {
              ('place', int _, int _) => true,
              _ => false,
            };
      });
      await _until(tester, choices);
      await _until(tester, find.byTooltip('Build'));
      expect(choices, findsNothing);
      await _until(
        tester,
        find.byWidgetPredicate(
          (widget) =>
              widget is NumerWordChoice &&
              widget.isSelected &&
              widget.label.endsWith('(2)'),
        ),
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('a press on a member opens their courses under raised words', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await _mount(tester);
    for (var i = 0; i < 3; i++) {
      await _go(tester, _next, i + 1);
    }
    expect(_guide(tester).isAbove, isFalse);
    await _until(tester, find.byType(UserSubjectsBottomSheet));
    await _until(tester, find.text('Tap anyone to see their study time'));
    await _frames(tester, 6);
    expect(
      find.descendant(
        of: find.byType(UserSubjectsBottomSheet),
        matching: find.text(tourMath),
      ),
      findsOneWidget,
    );
    expect(_guide(tester).isAbove, isTrue);
    expect(
      tester.getBottomLeft(find.byType(TourGuide)).dy - tourFade,
      lessThan(tester.getTopLeft(find.byType(UserSubjectsBottomSheet)).dy),
    );

    await _go(tester, _back, 2);
    await _frames(tester, 6);
    expect(find.byType(UserSubjectsBottomSheet), findsNothing);
    expect(_guide(tester).isAbove, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a listing opens on the ways to write to its seller', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await _mount(tester, modules: [mutoModule]);
    for (var i = 0; i < 4; i++) {
      await _go(tester, _next, i + 1);
    }
    await _until(tester, find.text('Write to the seller right away'));
    await _frames(tester, 6);
    expect(find.text('Telegram').hitTestable(), findsNothing);
    expect(find.text('Telegram'), findsOneWidget);
    expect(_guide(tester).isAbove, isTrue);
    expect(
      tester.getBottomLeft(find.text('Telegram')).dy,
      greaterThan(780),
      reason: 'the page keeps its real lower end',
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the settings try two colours and return to the first', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await _mount(tester, campus: false);
    for (var i = 0; i < 4; i++) {
      await _go(tester, _next, i + 1);
    }
    final state = tester.element(find.byType(SettingsScreen)).read<AppState>();
    final first = state.accentColor;
    final tried = <Color>[];
    void note() => tried.add(state.accentColor);
    state.addListener(note);
    for (var i = 0; i < 200 && !tried.contains(first); i++) {
      await _frames(tester, 1);
    }
    expect(tried, [emeraldAccent, coralAccent, first]);
    state.removeListener(note);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the classrooms turn to the whole day', (tester) async {
    addTearDown(tester.view.reset);
    await _mount(tester, modules: [roomsModule]);
    for (var i = 0; i < 4; i++) {
      await _go(tester, _next, i + 1);
    }
    expect(find.byType(RoomsDayGrid), findsNothing);
    await _until(tester, find.byType(RoomsDayGrid));
    await tester.pumpWidget(const SizedBox());
  });

  test('the words leave their side only when they hide what is shown', () {
    const screen = Size(400, 800);
    bool above(Rect? target, {bool isAbove = false}) =>
        wordsStandAbove(target, screen, 260, isAbove: isAbove);
    expect(above(const Rect.fromLTWH(0, 100, 400, 300)), isFalse);
    expect(above(const Rect.fromLTWH(0, 700, 400, 60)), isTrue);
    expect(above(null, isAbove: true), isTrue);
    expect(above(const Rect.fromLTWH(0, 300, 400, 200), isAbove: true), isTrue);
    expect(above(const Rect.fromLTWH(0, 0, 400, 80), isAbove: true), isFalse);
    // both sides hide a part of it
    expect(above(const Rect.fromLTWH(0, 200, 400, 600)), isTrue);
    expect(above(const Rect.fromLTWH(0, 20, 400, 600)), isFalse);
  });

  testWidgets('the sample never writes device preferences', (tester) async {
    addTearDown(tester.view.reset);
    const preferences = MethodChannel('plugins.flutter.io/shared_preferences');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final writes = <MethodCall>[];
    messenger.setMockMethodCallHandler(preferences, (call) async {
      if (call.method != 'getAll') writes.add(call);
      return call.method == 'getAll' ? <String, Object>{} : true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(preferences, null));
    var finished = 0;
    await _mount(
      tester,
      compact: true,
      autoplay: true,
      onFinished: () => finished++,
    );
    await _ended(tester, () => finished > 0);
    expect(finished, 1);
    expect(writes, isEmpty);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a whole sheet stands without a frame', (tester) async {
    await _mount(tester);
    for (var step = 1; step <= 3; step++) {
      await _go(tester, _next, step);
    }
    await _until(tester, find.byType(UserSubjectsBottomSheet));
    final veil = tester.widget<TourVeil>(find.byType(TourVeil)).liquid;
    for (var i = 0; i < 40 && veil.dim > 0.02; i++) {
      await _frames(tester, 1);
    }
    expect(veil.dim, lessThanOrEqualTo(0.02));
  });

  testWidgets('says nothing of the piano room while it is off', (tester) async {
    await _mount(
      tester,
      modules: [
        for (final module in moduleRegistry)
          if (module.id != 'clavis') module,
      ],
    );
    expect(_guide(tester).count, _screens.length - 1);
    expect(find.textContaining('Piano'), findsNothing);
    for (var step = 1; step < _screens.length - 1; step++) {
      await _go(tester, _next, step);
      expect(find.byType(PianoRoomFeature), findsNothing);
      expect(_guide(tester).title, isNot('Piano room'));
    }
  });
}
