import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/tour/stage/sample_state.dart';
import 'package:provider/provider.dart';
import 'package:numer_app/app/modules/module_registry.dart';
import 'package:numer_app/app/tour/tour_guide.dart';
import 'package:numer_app/app/tour/tour_layer.dart';
import 'package:numer_app/app/tour/tour_stop.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/campus/campus.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:numer_app/features/rooms/rooms.dart';
import 'package:numer_app/features/schedule/schedule.dart';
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
  HomeScreen,
  HomeScreen,
  HabitsScreen,
  StudyScreen,
  GroupsScreen,
  CampusScreen,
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
  bool autoplay = false,
  bool campus = true,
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
          modules: campus ? modules : const [],
          autoplay: autoplay,
          onFinished: onFinished ?? () {},
        ),
      ),
    ),
  );
  await _frames(tester);
}

int _step(WidgetTester tester) =>
    tester.widget<TourGuide>(find.byType(TourGuide).hitTestable()).step;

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

  testWidgets('autoplay skips Campus when the account has no visible modules', (
    tester,
  ) async {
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
      7,
    );
    await _ended(tester, () => finished > 0);
    expect(finished, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the real habit ring fills through a scripted tap', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await _mount(tester, compact: true);
    for (var i = 0; i < 3; i++) {
      await _go(tester, _next, i + 1);
    }
    final stage = tester.element(find.byType(HabitsScreen));
    final habits = stage.read<HabitService>();
    bool done = false;
    final subscription = habits.habitsStream(tourUid).listen((value) {
      done = value.first.last7.containsKey(dateKey(DateTime.now()));
    });
    await tester.pump();
    expect(done, isFalse);
    await _frames(tester, 23);
    expect(done, isTrue);
    unawaited(subscription.cancel());
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'the real builder opens, offers a different slot and takes a wish',
    (tester) async {
      addTearDown(tester.view.reset);
      await _mount(tester, modules: [scheduleModule]);
      for (var i = 0; i < 7; i++) {
        await _go(tester, _next, i + 1);
      }
      expect(
        find.byKey(const ValueKey<Object>(('MATH 162', 'R', 0))),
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
      Future<void> until(Finder finder) async {
        for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
          await _frames(tester, 1);
        }
        expect(finder, findsWidgets);
      }

      await until(choices);
      await until(
        find.ancestor(
          of: find.text('Mornings'),
          matching: find.byWidgetPredicate(
            (widget) => widget is NumerPressable && (widget.selected ?? false),
          ),
        ),
      );
      expect(choices, findsNothing);
      await until(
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

  testWidgets(
    'settings changes the sample accent and restores the starting accent',
    (tester) async {
      addTearDown(tester.view.reset);
      await _mount(tester, campus: false);
      for (var i = 0; i < 6; i++) {
        await _go(tester, _next, i + 1);
      }
      final state = tester
          .element(find.byType(SettingsScreen))
          .read<AppState>();
      final accent = state.accentColor;
      final changed = <Color>[];
      void observe() => changed.add(state.accentColor);
      state.addListener(observe);
      for (var i = 0; i < 200 && !changed.contains(accent); i++) {
        await _frames(tester, 1);
      }
      state.removeListener(observe);
      expect(
        changed,
        containsAllInOrder([
          const Color(0xFF10B981),
          const Color(0xFFFF7F50),
          accent,
        ]),
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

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
}
