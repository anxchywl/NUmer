import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/sessions/sessions.dart';

void main() {
  final start = DateTime(2026, 12, 2, 9);
  List<(int, PomodoroPhase?)> ends(PomodoroPhase phase, int completed) => [
    for (final end in phaseEnds(phase, completed, start.add(phase.length)))
      (end.at.difference(start).inMinutes, end.next),
  ];

  test('a pomodoro has four rounds and ends with the long break', () {
    expect(ends(PomodoroPhase.work, 0), [
      (25, PomodoroPhase.shortBreak),
      (30, PomodoroPhase.work),
      (55, PomodoroPhase.shortBreak),
      (60, PomodoroPhase.work),
      (85, PomodoroPhase.shortBreak),
      (90, PomodoroPhase.work),
      (115, PomodoroPhase.longBreak),
      (130, null),
    ]);
    expect(ends(PomodoroPhase.work, 0), hasLength(maxPhaseEnds));
  });

  test('from the middle only the rest is left', () {
    expect(ends(PomodoroPhase.shortBreak, 3), [
      (5, PomodoroPhase.work),
      (30, PomodoroPhase.longBreak),
      (45, null),
    ]);
    expect(ends(PomodoroPhase.longBreak, 0), [(15, null)]);
  });
}
