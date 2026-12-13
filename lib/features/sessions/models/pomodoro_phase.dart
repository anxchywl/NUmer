enum PomodoroPhase {
  work(Duration(minutes: 25)),
  shortBreak(Duration(minutes: 5)),
  longBreak(Duration(minutes: 15));

  const PomodoroPhase(this.length);

  final Duration length;
}

const _roundsToLongBreak = 4;

// null after the long break, a forgotten pomodoro would count study time all night
({PomodoroPhase phase, int completed})? phaseAfter(
  PomodoroPhase phase,
  int completed,
) {
  if (phase == PomodoroPhase.longBreak) return null;
  if (phase == PomodoroPhase.shortBreak) {
    return (phase: PomodoroPhase.work, completed: completed);
  }
  return completed + 1 >= _roundsToLongBreak
      ? (phase: PomodoroPhase.longBreak, completed: 0)
      : (phase: PomodoroPhase.shortBreak, completed: completed + 1);
}

// what follows is null at the last one
typedef PhaseEnd = ({DateTime at, PomodoroPhase? next});

const maxPhaseEnds = _roundsToLongBreak * 2;

// all ends of a pomodoro that is left alone from here on
List<PhaseEnd> phaseEnds(PomodoroPhase phase, int completed, DateTime first) {
  final ends = <PhaseEnd>[];
  var at = first;
  var next = phaseAfter(phase, completed);
  while (next != null) {
    ends.add((at: at, next: next.phase));
    at = at.add(next.phase.length);
    next = phaseAfter(next.phase, next.completed);
  }
  return [...ends, (at: at, next: null)];
}
