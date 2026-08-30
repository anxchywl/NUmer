import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/features/sessions/models/timer_plan.dart';

import 'session_harness.dart';

void main() {
  useSessions();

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
