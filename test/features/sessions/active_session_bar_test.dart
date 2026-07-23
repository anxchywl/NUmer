import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/sessions/models/timer_plan.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_ui/numer_ui.dart';

import 'session_harness.dart';

Widget _page([Widget bar = const ActiveSessionBar()]) =>
    Column(children: [bar, const SizedBox(height: 20)]);

double _height(WidgetTester tester) =>
    tester.getSize(find.byType(ActiveSessionBar)).height;

void main() {
  useSessions();

  sessionTest('grows in with a session and leaves nothing behind', (
    tester,
    h,
  ) async {
    await h.pump(_page());
    expect(_height(tester), 0);
    h.state.startStopwatch('math');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(_height(tester), inExclusiveRange(0, 86));
    await tester.pump(const Duration(seconds: 2));
    expect(_height(tester), 86);
    expect(tester.getSize(find.byType(NumerPressable)).height, 48);
    expect(find.textContaining('Stopwatch 0:0'), findsOneWidget);

    h.state.stopwatchStart['math'] = ago(minutes(2));
    await h.tap(find.text('Stop'));
    await tester.pump(const Duration(seconds: 2));
    expect(_height(tester), 0);
    expect(savedSessions.single.kind, 'stopwatch');
  });

  sessionTest('shows what is left of a planned timer', (tester, h) async {
    await tester.runAsync(() => TimerPlan.save('math', 1800));
    h.state.startTimer('math');
    h.state.timerStart['math'] = ago(minutes(5));
    await h.pump(_page());
    expect(
      find.textContaining(RegExp(r'^Timer 2(5:00|4:5\d) left$')),
      findsOneWidget,
    );
    await h.tap(find.text('Done'));
    expect(savedSessions.single.kind, 'timer');
    expect(await tester.runAsync(() => TimerPlan.load('math')), isNull);
  });

  sessionTest('a paused pomodoro says so and its reset keeps the time', (
    tester,
    h,
  ) async {
    h.state.startPomodoro('math');
    h.state.pomodoroPhaseStart['math'] = ago(minutes(5));
    h.state.pausePomodoro('math').ignore();
    await h.pump(_page());
    expect(find.text('Work 20:00 left, paused'), findsOneWidget);
    await h.tap(find.text('Reset'));
    expect(h.state.hasAnyActiveSession, isFalse);
    expect(savedSessions, hasLength(1));
  });

  sessionTest('a tap opens the course, the button only stops', (
    tester,
    h,
  ) async {
    final opened = <Course>[];
    h.state.startStopwatch('math');
    await h.pump(
      _page(ActiveSessionBar(onOpen: (_, course) => opened.add(course))),
    );
    await h.tap(find.textContaining('Calculus'));
    expect(opened.single.id, 'math');
    await h.tap(find.text('Stop'));
    expect(opened, hasLength(1));
    expect(h.state.hasAnyActiveSession, isFalse);
  });

  sessionTest('a deleted course can be stopped but not opened', (
    tester,
    h,
  ) async {
    var opened = 0;
    h.state.startStopwatch('gone');
    await h.pump(_page(ActiveSessionBar(onOpen: (_, _) => opened++)));
    await h.tap(find.text('Unknown course'));
    expect(opened, 0);
    await h.tap(find.text('Stop'));
    expect(h.state.hasAnyActiveSession, isFalse);
  });

  sessionTest('its parent does not rebuild every second', (tester, h) async {
    h.state.startStopwatch('math');
    var builds = 0;
    await h.pump(
      Builder(
        builder: (context) {
          builds++;
          return _page();
        },
      ),
    );
    final before = builds;
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(builds, before);
  });

  sessionTest('keeps its inset and fits small phones in all languages', (
    tester,
    h,
  ) async {
    h.state.startPomodoro('math');
    h.state.pausePomodoro('math').ignore();
    for (final locale in ['en', 'ru', 'kk']) {
      await h.pump(
        _page(const ActiveSessionBar(sideInset: 10)),
        locale: Locale(locale),
        width: 320,
        textScale: 1.3,
        brightness: Brightness.dark,
        reduceMotion: true,
      );
      expect(tester.takeException(), isNull, reason: locale);
      expect(tester.getTopLeft(find.textContaining('Calculus')).dx, 26);
    }
  });
}
