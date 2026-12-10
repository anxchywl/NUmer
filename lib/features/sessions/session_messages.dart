import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/notifications/notifications.dart';
import 'package:numer_app/core/notifications/session_notification_ids.dart';
import 'package:numer_app/l10n/app_localizations.dart';

// scheduled ahead, so they come while the app sleeps
class SessionMessages {
  SessionMessages(this._now);

  final DateTime Function() _now;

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
