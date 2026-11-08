import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/sessions/session_actions.dart';
import 'package:numer_app/features/sessions/sessions.dart';

import '../features/sessions/session_harness.dart';

// a session over midnight is stored in parts
int get _stored => savedSessions.fold(0, (sum, s) => sum + s.seconds);

DateTime _wholeSeconds(Duration time) =>
    ago(time).copyWith(millisecond: 0, microsecond: 0);

void main() {
  useSessions();

  void expectSaved(SessionHarness h, DateTime start, int minutes) {
    expect(_stored, minutes * 60);
    expect(h.state.minutesFor('math'), minutes);
    expect(
      savedSessions.map((s) => s.endUtcMs).reduce((a, b) => a > b ? a : b),
      start.add(Duration(minutes: minutes)).millisecondsSinceEpoch,
    );
    expect(h.state.hasAnyActiveSession, isFalse);
  }

  DateTime runStopwatch(SessionHarness h) {
    h.state.stopwatchRunning['math'] = true;
    return h.state.stopwatchStart['math'] = _wholeSeconds(minutes(600));
  }

  DateTime runTimer(SessionHarness h, Duration since) {
    h.state.timerRunning['math'] = true;
    return h.state.timerStart['math'] = _wholeSeconds(since);
  }

  sessionTest('the watcher saves three hours of a forgotten stopwatch', (
    tester,
    h,
  ) async {
    final start = runStopwatch(h);
    await h.pump(const AutoFinishWatcher());
    await tester.pump(const Duration(seconds: 1));
    await h.settle();
    expectSaved(h, start, 180);
  });

  for (final kind in ['stopwatch', 'timer']) {
    sessionTest('done pressed late saves three hours of a $kind', (
      tester,
      h,
    ) async {
      final start = kind == 'timer'
          ? runTimer(h, minutes(600))
          : runStopwatch(h);
      late BuildContext page;
      await h.pump(
        Builder(
          builder: (context) {
            page = context;
            return const SizedBox();
          },
        ),
      );
      finishSession(page, id: 'math', kind: kind).ignore();
      await h.settle();
      expectSaved(h, start, 180);
    });
  }

  sessionTest('a stop past the plan of a timer saves the plan', (
    tester,
    h,
  ) async {
    await tester.runAsync(() => TimerPlan.save('math', 25 * 60));
    final start = runTimer(h, minutes(40));
    await tester.runAsync(() => h.state.stopTimer('math'));
    expectSaved(h, start, 25);
  });

  sessionTest('a longer plan of an old version is cut to three hours', (
    tester,
    h,
  ) async {
    await tester.runAsync(() => TimerPlan.save('math', 5 * 3600));
    final start = runTimer(h, minutes(600));
    await tester.runAsync(h.state.enforceActiveSessionBounds);
    expectSaved(h, start, 180);
  });

  sessionTest('signing out late saves the plan', (tester, h) async {
    await tester.runAsync(() => TimerPlan.save('math', 25 * 60));
    final start = runTimer(h, minutes(40));
    await tester.runAsync(h.state.stopAndSaveAllActiveSessions);
    expectSaved(h, start, 25);
  });

  void runPomodoro(SessionHarness h, Duration since, {Duration? before}) {
    h.state.pomodoroRunning['math'] = true;
    h.state.pomodoroPhase['math'] = PomodoroPhase.work;
    h.state.pomodoroPhaseElapsed['math'] = before ?? Duration.zero;
    h.state.pomodoroPhaseStart['math'] = _wholeSeconds(since);
  }

  sessionTest('a pomodoro reset after a sleep saves its rounds only', (
    tester,
    h,
  ) async {
    runPomodoro(h, minutes(600));
    await tester.runAsync(() => h.state.resetPomodoroAndSave('math'));
    expect(_stored, 4 * 25 * 60);
    expect(h.state.minutesFor('math'), 100);
    expect(h.state.hasAnyActiveSession, isFalse);
  });

  sessionTest('a resumed round is not longer than a round', (tester, h) async {
    // twenty minutes before the pause, the last five ended two minutes ago
    runPomodoro(h, minutes(7), before: minutes(20));
    await tester.runAsync(h.state.enforceActiveSessionBounds);
    expect(_stored, 25 * 60);
    expect(h.state.pomodoroPhase['math'], PomodoroPhase.shortBreak);
    await tester.runAsync(() => h.state.resetPomodoro('math'));
  });
}
