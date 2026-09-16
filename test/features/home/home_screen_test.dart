import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/home/header/home_streak.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/features/study/study.dart';

import 'home_fakes.dart';
import 'home_harness.dart';

const _offline = 'No connection. Your changes are saved on this device.';
const _failed = 'Could not sync. Your changes are saved on this device.';
const _parked = 'Some changes could not sync. They are kept on this device.';

void main() {
  testWidgets('home shows the default widgets and mounts the watchers', (
    tester,
  ) async {
    final home = HomeHarness();
    await home.pump(tester);

    for (final face in [
      'today small',
      'habits small',
      'upcoming medium',
      'week medium',
    ]) {
      expect(find.text(face, skipOffstage: false), findsOneWidget);
    }
    for (final type in [
      AutoFinishWatcher,
      ActiveSessionBar,
      FirstRunCreditsGate,
    ]) {
      expect(find.byType(type, skipOffstage: false), findsOneWidget);
    }
  });

  testWidgets('the running session opens the course page', (tester) async {
    await HomeHarness().pump(tester);

    final bar = tester.widget<ActiveSessionBar>(
      find.byType(ActiveSessionBar, skipOffstage: false),
    );
    expect(bar.onOpen, openCourseSheet);
  });

  testWidgets('a tap on a tile reaches its face', (tester) async {
    final home = HomeHarness();
    await home.pump(tester);

    await tester.tap(find.text('today small'));
    await tester.pumpAndSettle();

    expect(home.opened, ['today']);
  });

  testWidgets('the header shows a running streak', (tester) async {
    final home = HomeHarness(state: FakeState()..streakCount = 12)
      ..studiedToday = true;
    await home.pump(tester);

    expect(find.text('12'), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('Studied today')), findsOneWidget);
    expect(find.byType(ShellAvatarButton), findsOneWidget);
  });

  testWidgets('the header without a streak shows only the date', (
    tester,
  ) async {
    await HomeHarness().pump(tester);

    expect(find.bySemanticsLabel(RegExp('Studied today')), findsNothing);
    expect(find.byType(HomeStreak), findsOneWidget);
    expect(find.textContaining('streak'), findsNothing);
  });

  double gridTop(WidgetTester tester) =>
      tester.getTopLeft(find.text('today small')).dy;

  double presence(WidgetTester tester) =>
      tester.widget<HomeStreak>(find.byType(HomeStreak)).presence;

  testWidgets('a first streak comes beside the avatar, a lost one leaves', (
    tester,
  ) async {
    final home = HomeHarness();
    await home.pump(tester);
    final before = gridTop(tester);

    home.state.setStreak(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(presence(tester), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(gridTop(tester), before);
    final streak = tester.getRect(find.text('day streak'));
    final avatar = tester.getRect(find.byType(ShellAvatarButton));
    expect(avatar.left - streak.right, inInclusiveRange(0, NumerSpace.lg));

    home.state.setStreak(0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);
  });

  testWidgets('a streak started under a page waits for home', (tester) async {
    final home = HomeHarness();
    await home.pump(tester);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      DialogRoute<void>(
        context: navigator.context,
        builder: (_) => const Text('over home'),
      ),
    );
    await tester.pumpAndSettle();
    home.state.setStreak(1);
    await tester.pumpAndSettle();
    expect(presence(tester), 0);

    navigator.pop();
    await tester.pumpAndSettle();
    expect(presence(tester), 1);
  });

  for (final (name, sync, shown) in [
    ('offline', FakeSync(status: SyncStatus.offline), _offline),
    (
      'failed',
      FakeSync(status: SyncStatus.offline, lastError: 'boom'),
      _failed,
    ),
    ('up to date', FakeSync(), null),
    ('holding refused records', FakeSync(hasParkedRecords: true), _parked),
  ]) {
    testWidgets('the sync line when $name', (tester) async {
      await HomeHarness(sync: sync).pump(tester);

      for (final line in [_offline, _failed, _parked]) {
        expect(find.text(line), line == shown ? findsOneWidget : findsNothing);
      }
    });
  }

  testWidgets('pulling forces a sync and a feed read, with no token', (
    tester,
  ) async {
    final home = HomeHarness();
    await home.pump(tester);

    await tester.fling(
      find.text('upcoming medium'),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();

    expect(home.sync.forced, [true]);
    // the first read is the unforced one after the first frame
    expect(home.feed.forced, [false, true]);
    expect(home.session.tokenReads, 0);
  });

  testWidgets('without gpa its tile is skipped but stays stored', (
    tester,
  ) async {
    final home = HomeHarness();
    await home.pump(
      tester,
      hasGpa: false,
      stored: {
        'home_layout_v1_u1':
            '[{"id":1,"kind":"today","size":"small"},'
            '{"id":2,"kind":"gpa","size":"small"},'
            '{"id":3,"kind":"habits","size":"small"}]',
      },
    );
    expect(find.text('gpa small'), findsNothing);

    home.grid(tester).moveBy(3, -1);
    await tester.pumpAndSettle();

    expect(home.kinds, ['habits', 'gpa', 'today']);
  });

  testWidgets('an empty home still opens editing', (tester) async {
    final home = HomeHarness();
    await home.pump(tester, stored: {'home_layout_v1_u1': '[]'});

    await tester.tap(find.text('Edit Home'));
    await tester.pump();

    expect(home.grid(tester).isEditing, isTrue);
  });

  for (final locale in ['en', 'ru', 'kk']) {
    for (final brightness in Brightness.values) {
      testWidgets('home fits 320 points in $locale, ${brightness.name}', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 568);
        addTearDown(tester.view.reset);
        final home = HomeHarness(state: FakeState()..streakCount = 123)
          ..studiedToday = brightness == Brightness.dark;
        await home.pump(
          tester,
          locale: Locale(locale),
          textScale: 1.3,
          brightness: brightness,
        );
        await tester.pump();
        home.grid(tester).openMenu(2);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        home.grid(tester).enterEdit();
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(tester.takeException(), isNull);
      });
    }
  }
}
