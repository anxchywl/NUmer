import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/features/sessions/models/timer_plan.dart';

import 'session_harness.dart';

Future<void> _study(SessionHarness h) async {
  h.state.startStopwatch('math');
  h.state.stopwatchStart['math'] = ago(minutes(5));
  h.state.stopStopwatch('math').ignore();
  await h.settle();
}

// how long the sign out waited, in tenths of a second
Future<bool> _ends(SessionHarness h, {int turns = 20}) async {
  var ended = false;
  h.state.waitForPendingReflections().then((_) => ended = true).ignore();
  for (var turn = 0; turn < turns; turn++) {
    await h.tester.pump(const Duration(milliseconds: 100));
  }
  return ended;
}

void main() {
  useSessions();

  sessionTest('a stopped session tells the shell about its note', (
    tester,
    h,
  ) async {
    var offered = 0;
    h.state.addListener(() => offered = h.state.pendingReflections.length);
    await _study(h);
    expect(offered, 1);

    h.state.popPendingReflection();
    expect(offered, 0);
    h.state.startTimer('phys');
    h.state.timerStart['phys'] = ago(minutes(5));
    h.state.stopTimer('phys').ignore();
    await h.settle();
    expect(offered, 1);
  });

  sessionTest('signing out does not wait for a note nobody can show', (
    tester,
    h,
  ) async {
    await _study(h);
    expect(h.state.pendingReflections, hasLength(1));
    expect(await _ends(h), isTrue);
    expect(h.state.pendingReflections, isEmpty);
  });

  sessionTest('signing out does not wait with quick notes off', (
    tester,
    h,
  ) async {
    h.state.setQuickNotesEnabled(false).ignore();
    await _study(h);
    expect(h.state.pendingReflections, isEmpty);
    expect(await _ends(h, turns: 1), isTrue);
  });

  sessionTest('signing out waits while the note is being written', (
    tester,
    h,
  ) async {
    await _study(h);
    await h.pump(
      const ReflectionBottomSheet(sessionId: 'any', durationSeconds: 300),
    );
    expect(await _ends(h, turns: 50), isFalse);
    h.state.popPendingReflection();
    await tester.pump(const Duration(milliseconds: 100));
    expect(await _ends(h, turns: 1), isTrue);
  });

  sessionTest('the watcher follows the plan of a restarted timer', (
    tester,
    h,
  ) async {
    await h.pump(const AutoFinishWatcher());
    TimerPlan.save('math', 1800).ignore();
    h.state.startTimer('math');
    await h.settle();
    h.state.stopTimer('math').ignore();
    TimerPlan.save('math', 3600).ignore();
    h.state.startTimer('math');
    h.state.timerStart['math'] = ago(minutes(40));
    await h.settle();
    await h.settle();
    expect(h.state.timerRunning['math'], isTrue);
    h.state.timerStart['math'] = ago(minutes(61));
    await h.settle();
    await h.settle();
    expect(h.state.hasAnyActiveSession, isFalse);
  });
}
