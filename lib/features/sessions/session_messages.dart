import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/notifications/notifications.dart';
import 'package:numer_app/core/notifications/recording_notification_service.dart';
import 'package:numer_app/core/notifications/session_notification_ids.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'models/active_session_info.dart';
import 'models/pomodoro_phase.dart';

String phaseEndTitle(AppLocalizations l10n, PomodoroPhase? next) =>
    switch (next) {
      PomodoroPhase.work => l10n.pomodoroWorkNow,
      PomodoroPhase.shortBreak => l10n.pomodoroBreakNow,
      PomodoroPhase.longBreak => l10n.pomodoroLongBreakNow,
      null => l10n.pomodoroDone,
    };

PomodoroInfoCallback livePomodoro(
  AppLocalizations l10n,
  PomodoroPhase phase,
  int completed,
  Duration remaining,
) => (
  phase: pomodoroPhaseLabel(l10n, phase),
  ended: phaseEndTitle(l10n, phaseAfter(phase, completed)?.phase),
  remaining: remaining,
);

// scheduled ahead, so they come while the app sleeps
class SessionMessages {
  SessionMessages(this._now);

  final DateTime Function() _now;

  // a pause right after the start must not overtake it
  Future<void> _pomodoro = Future.value();

  Future<void> timerEnds(
    AppLocalizations l10n,
    String courseId,
    String course,
    DateTime at,
  ) => _schedule(
    sessionNotificationId('timer', courseId),
    l10n.timerDoneTitle,
    l10n.timerDoneBody(_short(course)),
    at,
  );

  Future<void> cancelTimer(String courseId) =>
      Notifs.cancel(sessionNotificationId('timer', courseId));

  Future<void> stopwatchEnds(
    AppLocalizations l10n,
    String courseId,
    String course,
    DateTime at,
  ) => _schedule(
    sessionNotificationId('stopwatch', courseId),
    l10n.stopwatchDoneTitle,
    l10n.stopwatchDoneBody(_short(course)),
    at,
  );

  Future<void> cancelStopwatch(String courseId) =>
      Notifs.cancel(sessionNotificationId('stopwatch', courseId));

  Future<void> pomodoroEnds(
    AppLocalizations l10n,
    String courseId,
    String course,
    List<PhaseEnd> ends,
  ) => _inTurn(() async {
    for (var slot = 0; slot < maxPhaseEnds; slot++) {
      final id = _pomodoroId(slot, courseId);
      await Notifs.cancel(id);
      if (slot >= ends.length) continue;
      final (:at, :next) = ends[slot];
      await _schedule(id, phaseEndTitle(l10n, next), _short(course), at);
    }
  });

  Future<void> cancelPomodoro(String courseId) => _inTurn(() async {
    for (var slot = 0; slot < maxPhaseEnds; slot++) {
      await Notifs.cancel(_pomodoroId(slot, courseId));
    }
  });

  Future<void> _inTurn(Future<void> Function() change) =>
      _pomodoro = _pomodoro.then((_) => change(), onError: (_) => change());

  int _pomodoroId(int slot, String courseId) =>
      sessionNotificationId('pomodoro_$slot', courseId);

  Future<void> goalReached(
    AppLocalizations l10n,
    String courseId,
    String course, {
    required bool isDaily,
  }) => Notifs.showImmediate(
    id: sessionNotificationId(
      isDaily ? 'progress_day' : 'progress_week',
      courseId,
    ),
    title: isDaily ? l10n.goalDayReached : l10n.goalWeekReached,
    body: course,
    payload: const NotificationPayload(routeTabStudy),
  );

  Future<void> _schedule(int id, String title, String body, DateTime at) async {
    if (!at.isAfter(_now())) return;
    await Notifs.scheduleOnce(
      id: id,
      title: title,
      body: body,
      whenLocal: at,
      payload: const NotificationPayload(routeTabStudy),
    );
  }

  String _short(String course) => course
      .replaceAll(RegExp(r'\s*\([^)]*\)'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
