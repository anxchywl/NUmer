import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import 'models/active_session_info.dart';
import 'models/timer_plan.dart';

// tells what is already running, false when nothing is
bool refusesSecondSession(BuildContext context) {
  final state = context.read<AppState>();
  final info = activeSessionInfo(state);
  if (info == null) return false;
  final l10n = AppLocalizations.of(context)!;
  final kind = switch (info.kind) {
    'timer' => l10n.timer,
    'stopwatch' => l10n.stopwatch,
    _ => l10n.pomodoro,
  };
  final course = courseOfSession(state, info.id);
  showAppMessage(
    context,
    course == null
        ? l10n.anotherSessionRunning(kind)
        : l10n.anotherSessionRunningOn(
            kind,
            courseNameWithoutParentheses(course.name),
          ),
    isError: true,
  );
  return true;
}

// saving takes a moment, in which a second tap would save the time again
Future<void>? _saving;

bool get isSavingSession => _saving != null;

// a session started earlier would lose its plan and notification to the ending one
Future<void> sessionSaved() async => _saving;

// stops the timer and forgets its plan, the seconds are what was saved
Future<int> stopPlannedTimer(
  AppState state,
  String id, {
  DateTime? forcedEnd,
}) => _whileSaving(() async {
  final seconds = await state.stopTimer(id, forcedEnd: forcedEnd);
  await TimerPlan.clear(id);
  return seconds;
});

Future<T> _whileSaving<T>(Future<T> Function() save) async {
  final done = Completer<void>();
  _saving = done.future;
  try {
    return await save();
  } finally {
    _saving = null;
    done.complete();
  }
}

// stops the session, keeps its time and says so
Future<void> finishSession(
  BuildContext context, {
  required String id,
  required String kind,
}) async {
  final state = context.read<AppState>();
  final now = activeSessionInfo(state);
  // the watcher was faster
  if (now?.id != id || now?.kind != kind || isSavingSession) return;
  final l10n = AppLocalizations.of(context)!;
  final name = courseOfSession(state, id)?.name ?? l10n.unknownCourse;
  // the page may close while the session is saved
  final host = Navigator.of(context).context;

  final isSaved = kind == 'timer'
      ? await stopPlannedTimer(state, id) > 0
      : await _whileSaving(() => _stop(state, id, kind));

  if (!host.mounted) return;
  final message = isSaved
      ? l10n.timeSavedMessage(courseNameWithoutParentheses(name))
      : kind == 'pomodoro'
      ? l10n.pomodoroResetDone
      : l10n.nothingToSave;
  showAppMessage(host, message);
}

// whether there was time to save
Future<bool> _stop(AppState state, String id, String kind) async {
  if (kind == 'stopwatch') return await state.stopStopwatch(id) > 0;
  final hasWork =
      !state.pomodoroIsOnBreak(id) &&
      state.currentPomodoroElapsed(id).inSeconds > 0;
  await state.resetPomodoroAndSave(id);
  return hasWork;
}
