import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/sessions/models/timer_plan.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/features/sessions/widgets/session_button.dart';
import 'package:numer_ui/numer_ui.dart';

import '../home/home_fakes.dart';
import 'session_harness.dart';

Widget _page([String id = 'math']) => SingleChildScrollView(
  child: Column(
    children: [
      const SizedBox(height: 320),
      CourseTimerCard(course: course(id, 'Calculus II')),
      const SizedBox(height: 600),
    ],
  ),
);

bool _works(WidgetTester tester, String label) =>
    tester
        .widget<SessionButton>(find.widgetWithText(SessionButton, label))
        .onTap !=
    null;

Finder _button(String label) => find.widgetWithText(SessionButton, label);

int _studied() =>
    savedSessions.fold(0, (sum, session) => sum + session.seconds);

void main() {
  useSessions();

  Future<void> type(WidgetTester tester, int field, String text) =>
      tester.enterText(find.byType(TextField).at(field), text);

  sessionTest('a timer starts, counts down and is saved', (tester, h) async {
    await h.pump(_page());
    expect(_works(tester, 'Done'), isFalse);
    await type(tester, 1, '45');
    await h.tap(_button('Start'));
    expect(h.state.timerRunning['math'], isTrue);
    expect(find.text('left of 45 min'), findsOneWidget);
    expect(_works(tester, 'Start'), isFalse);
    expect(
      tester.widget<TextField>(find.byType(TextField).first).enabled,
      false,
    );

    h.state.timerStart['math'] = ago(minutes(10));
    await h.pump(const SizedBox());
    await h.pump(_page());
    expect(find.textContaining(RegExp(r'^3(5:00|4:5\d)$')), findsOneWidget);
    expect(find.text('45'), findsOneWidget);

    await h.tap(_button('Done'));
    expect(h.state.hasAnyActiveSession, isFalse);
    expect(savedSessions.single.kind, 'timer');
    expect(find.text('Up to 3 h'), findsOneWidget);
  });

  sessionTest('a stopwatch starts, runs and is saved', (tester, h) async {
    await h.pump(_page());
    await h.tap(find.text('Stopwatch'));
    await h.tap(_button('Start'));
    expect(h.state.stopwatchRunning['math'], isTrue);
    h.state.stopwatchStart['math'] = ago(const Duration(hours: 1, minutes: 5));
    await h.pump(const SizedBox());
    await h.pump(_page());
    expect(find.textContaining(RegExp(r'^1:05:0\d$')), findsOneWidget);
    await h.tap(_button('Done'));
    // two of them when it began before midnight
    expect({for (final saved in savedSessions) saved.kind}, {'stopwatch'});
    expect(h.state.hasAnyActiveSession, isFalse);
  });

  sessionTest('a pomodoro pauses, resumes, skips a break and is reset', (
    tester,
    h,
  ) async {
    await h.pump(_page());
    await h.tap(find.text('Pomodoro'));
    expect(find.text('Long break'), findsNothing);
    await h.tap(_button('Start'));
    expect(find.text('0 of 4 rounds done'), findsOneWidget);

    await h.tap(_button('Pause'));
    expect(h.state.pomodoroPaused['math'], isTrue);
    expect(find.text('Work, paused'), findsOneWidget);
    await h.tap(_button('Resume'));
    expect(h.state.pomodoroPaused['math'], isFalse);

    // the round ends while nobody touches the card
    h.state.pomodoroPhaseStart['math'] = ago(minutes(26));
    await h.tick();
    expect(find.text('Short break'), findsOneWidget);
    expect(find.bySemanticsLabel('1 of 4 rounds done'), findsOneWidget);
    await h.tap(find.text('Skip break'));
    expect(find.text('Work'), findsOneWidget);

    h.state.pomodoroPhaseStart['math'] = ago(minutes(3));
    await h.tap(_button('Reset'));
    expect(h.state.hasAnyActiveSession, isFalse);
    expect(savedSessions, hasLength(2));
  });

  sessionTest('a second tap on done saves once', (tester, h) async {
    await h.pump(_page());
    h.state.startPomodoro('math');
    h.state.pomodoroPhaseStart['math'] = ago(minutes(3));
    await h.pump(const SizedBox());
    await h.pump(_page());
    await tester.tap(_button('Reset'));
    await tester.tap(_button('Reset'));
    await h.settle();
    expect(savedSessions, hasLength(1));
  });

  sessionTest('start right after done keeps the plan of the new timer', (
    tester,
    h,
  ) async {
    await h.pump(_page());
    await type(tester, 1, '45');
    await h.tap(_button('Start'));
    h.state.timerStart['math'] = ago(minutes(10));
    await tester.tap(_button('Done'));
    await tester.pump();
    expect(_works(tester, 'Start'), isTrue);
    await tester.tap(_button('Start'));
    await h.settle();
    expect(h.state.timerRunning['math'], isTrue);
    expect(savedSessions, hasLength(1));
    expect(await tester.runAsync(() => TimerPlan.load('math')), 45 * 60);
  });

  sessionTest('a round that saves slowly counts once', (tester, h) async {
    await h.pump(_page());
    h.state.startPomodoro('math');
    h.state.pomodoroPhaseStart['math'] = ago(minutes(26));
    // three ticks, and storage answers none of them yet
    for (var tick = 0; tick < 3; tick++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await h.settle();
    expect(h.state.pomodoroPhase['math'], PomodoroPhase.shortBreak);
    expect(h.state.pomodoroCompletedWorkFor('math'), 1);
    expect(savedSessions, hasLength(1));
    expect(h.state.todaySecondsFor('math'), lessThanOrEqualTo(25 * 60));
    h.state.resetPomodoro('math').ignore();
  });

  sessionTest('a forgotten pomodoro stops after four rounds', (
    tester,
    h,
  ) async {
    await h.pump(_page());
    await h.tap(find.text('Pomodoro'));
    h.state.startPomodoro('math');
    // midnight cuts a session in two and would drop the parts of a second
    final start = ago(minutes(10 * 60));
    h.state.pomodoroPhaseStart['math'] = start.subtract(
      Duration(
        milliseconds: start.millisecond,
        microseconds: start.microsecond,
      ),
    );
    // a phase ends on each tick, and there are eight in a set
    for (var tick = 0; tick < 10; tick++) {
      await h.tick();
    }
    expect(h.state.hasAnyActiveSession, isFalse);
    expect(_studied(), 4 * 25 * 60);
    expect(find.text('25:00'), findsOneWidget);
    expect(find.text('0 of 4 rounds done'), findsOneWidget);
  });

  sessionTest('skipping the long break starts the next set', (tester, h) async {
    await h.pump(_page());
    h.state.startPomodoro('math');
    h.state.pomodoroCompletedWork['math'] = 3;
    h.state.pomodoroPhaseStart['math'] = ago(minutes(26));
    await h.tick();
    expect(h.state.pomodoroPhase['math'], PomodoroPhase.longBreak);
    expect(h.state.pomodoroPhaseDurationFor('math'), minutes(15));
    h.state.skipPomodoroBreak('math').ignore();
    await h.settle();
    expect(h.state.pomodoroRunning['math'], isTrue);
    expect(h.state.pomodoroPhase['math'], PomodoroPhase.work);
    expect(h.state.pomodoroCompletedWorkFor('math'), 0);
    h.state.resetPomodoro('math').ignore();
  });

  sessionTest('a reset during a slow save does not start a break', (
    tester,
    h,
  ) async {
    await h.pump(_page());
    h.state.startPomodoro('math');
    h.state.pomodoroPhaseStart['math'] = ago(minutes(26));
    await tester.pump(const Duration(seconds: 1));
    h.state.resetPomodoroAndSave('math').ignore();
    await h.settle();
    expect(h.state.hasAnyActiveSession, isFalse);
    expect(savedSessions, hasLength(1));
  });

  sessionTest('skip break takes taps on 48 points', (tester, h) async {
    await h.pump(_page());
    await h.tap(find.text('Pomodoro'));
    await h.tap(_button('Start'));
    final height = tester.getSize(find.byType(CourseTimerCard)).height;
    expect(find.text('Skip break'), findsNothing);
    h.state.pomodoroPhaseStart['math'] = ago(minutes(26));
    await h.tick();
    expect(tester.getSize(find.byType(CourseTimerCard)).height, height);
    final skip = find.ancestor(
      of: find.text('Skip break'),
      matching: find.byType(NumerPressable),
    );
    expect(tester.getSize(skip.first).height, 48);
    h.state.resetPomodoro('math').ignore();
  });

  sessionTest('another running session is named and keeps running', (
    tester,
    h,
  ) async {
    await h.pump(_page());
    h.state.startStopwatch('phys');
    await h.settle();
    await h.tap(find.text('Pomodoro'));
    await tester.tap(_button('Start'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('General Physics'), findsOneWidget);
    expect(h.state.pomodoroRunning['math'], isNot(true));
    expect(h.state.stopwatchRunning['phys'], isTrue);
  });

  sessionTest('an empty time asks for one', (tester, h) async {
    await h.pump(_page());
    await tester.tap(_button('Start'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(h.l10n.enterTimeFirst), findsOneWidget);
    expect(h.state.hasAnyActiveSession, isFalse);
  });

  sessionTest('more than three hours becomes three', (tester, h) async {
    await h.pump(_page());
    await type(tester, 0, '5');
    await tester.tap(_button('Start'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('3 h is the longest session'), findsOneWidget);
    await h.settle();
    expect(find.text('left of 3 h'), findsOneWidget);
    expect(h.state.timerRunning['math'], isTrue);
  });

  sessionTest('leaving a running pomodoro asks first', (tester, h) async {
    await h.pump(_page());
    h.state.startPomodoro('math');
    h.state.pomodoroPhaseStart['math'] = ago(minutes(3));
    await h.pump(const SizedBox());
    await h.pump(_page());

    await h.tap(find.text('Timer'));
    expect(find.text('Leave Pomodoro?'), findsOneWidget);
    await h.tap(find.text('Cancel'));
    expect(h.state.pomodoroRunning['math'], isTrue);
    expect(find.text('0 of 4 rounds done'), findsOneWidget);

    await h.tap(find.text('Timer'));
    await h.tap(find.text('Reset').last);
    expect(h.state.hasAnyActiveSession, isFalse);
    expect(savedSessions, hasLength(1));
    expect(find.byType(TextField), findsNWidgets(3));
  });

  sessionTest('closing the page leaves the pomodoro running', (
    tester,
    h,
  ) async {
    await h.pump(_page());
    h.state.startPomodoro('math');
    await h.pump(const SizedBox());
    h.state.pomodoroPhaseStart['math'] = ago(minutes(26));
    await h.tick();
    expect(h.state.pomodoroPhase['math'], PomodoroPhase.shortBreak);
    expect(savedSessions, hasLength(1));
    // its notification keeps a timer of its own
    h.state.resetPomodoro('math').ignore();
  });

  sessionTest('typing leaves the fields and done above the keyboard', (
    tester,
    h,
  ) async {
    await h.pump(_page());
    await tester.tap(find.byType(TextField).at(1));
    await tester.pump();
    tester.view.viewInsets = const FakeViewPadding(bottom: keyboardHeight);
    await h.settle();
    expect(_button('Start').hitTestable(), findsNothing);
    expect(find.text('Stopwatch').hitTestable(), findsNothing);
    expect(
      tester.getBottomLeft(_button('Done')).dy,
      lessThanOrEqualTo(screenHeight - keyboardHeight),
    );
    // two digits move on to the seconds
    await type(tester, 1, '25');
    await tester.pump();
    expect(
      tester
          .widget<TextField>(find.byType(TextField).at(2))
          .focusNode!
          .hasFocus,
      isTrue,
    );
    await tester.tap(_button('Done'));
    tester.view.viewInsets = FakeViewPadding.zero;
    await h.settle();
    expect(find.text('25:00'), findsOneWidget);
    expect(_button('Start').hitTestable(), findsOneWidget);
  });

  sessionTest('every mode fits small phones, large text and all languages', (
    tester,
    h,
  ) async {
    await h.pump(_page());
    for (final locale in ['en', 'ru', 'kk']) {
      for (var mode = 0; mode < 3; mode++) {
        await h.pump(const SizedBox());
        await h.pump(
          _page(),
          locale: Locale(locale),
          width: 320,
          textScale: 1.3,
          brightness: Brightness.dark,
          reduceMotion: true,
        );
        await h.tap(
          find.text(
            [h.l10n.timerTab, h.l10n.stopwatchTab, h.l10n.pomodoroTab][mode],
          ),
        );
        expect(tester.takeException(), isNull, reason: '$locale $mode');
      }
    }
  });
}
