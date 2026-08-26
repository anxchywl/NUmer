import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/l10n/app_localizations.dart';

bool hasAnyActiveSessionIn(AppState s) =>
    s.timerRunning.values.any((v) => v == true) ||
    s.stopwatchRunning.values.any((v) => v == true) ||
    s.pomodoroRunning.values.any((v) => v == true);

({String kind, String id})? activeSessionInfo(AppState s) {
  final t = s.timerRunning.entries.firstWhere(
    (e) => e.value == true,
    orElse: () => const MapEntry<String, bool>('', false),
  );
  if (t.value == true) return (kind: 'timer', id: t.key);
  final p = s.pomodoroRunning.entries.firstWhere(
    (e) => e.value == true,
    orElse: () => const MapEntry<String, bool>('', false),
  );
  if (p.value == true) return (kind: 'pomodoro', id: p.key);
  final sw = s.stopwatchRunning.entries.firstWhere(
    (e) => e.value == true,
    orElse: () => const MapEntry<String, bool>('', false),
  );
  if (sw.value == true) return (kind: 'stopwatch', id: sw.key);
  return null;
}

// from here on the running session saves the time itself
DateTime? runningSince(AppState s) => switch (activeSessionInfo(s)) {
  (kind: 'timer', :final id) => s.timerStart[id],
  (kind: 'stopwatch', :final id) => s.stopwatchStart[id],
  (kind: 'pomodoro', :final id) => s.pomodoroPhaseStart[id]?.subtract(
    s.pomodoroPhaseElapsed[id] ?? Duration.zero,
  ),
  _ => null,
};

// null for a session whose course is gone
Course? courseOfSession(AppState s, String id) =>
    s.courses.where((course) => course.id == id).firstOrNull;

String pomodoroPhaseLabel(AppLocalizations l10n, PomodoroPhase phase) =>
    switch (phase) {
      PomodoroPhase.work => l10n.work,
      PomodoroPhase.shortBreak => l10n.shortBreak,
      PomodoroPhase.longBreak => l10n.longBreak,
    };
