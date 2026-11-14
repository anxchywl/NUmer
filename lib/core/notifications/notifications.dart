import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:numer_app/core/observability/crash_reporter.dart';
import 'local_time_zone.dart';
import 'notification_payload.dart';
import 'notification_taps.dart';

// wraps flutter_local_notifications for reminders, alarms and session notifications
class Notifs {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _inited = false;
  static const _channelId = 'reminders_channel';
  static const _channelName = 'Notifications';
  static const _channelDescription = 'Timers, alarms, and nudges.';

  // the background isolate has no crash reporting set up, so it keeps this one
  static CrashReporter crashReporter = NoopCrashReporter();

  /// initializes the notification plugin
  /// isBackground is true when called from a background isolate
  static Future<void> init({bool isBackground = false}) async {
    if (_inited) return;

    await initLocalTimeZone(
      crashReporter,
      timeout: isBackground ? const Duration(seconds: 2) : null,
    );
    await _initPlugin();
    await _createChannel();

    _inited = true;
  }

  // the only initialize call, a second one would drop the tap callback
  static Future<void> _initPlugin() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestSoundPermission: false,
      requestBadgePermission: false,
    );
    const initSetting = InitializationSettings(android: android, iOS: ios);

    await _plugin.initialize(
      settings: initSetting,
      onDidReceiveNotificationResponse:
          NotificationTaps.instance.onLocalResponse,
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch == null || !launch.didNotificationLaunchApp) return;
    final response = launch.notificationResponse;
    if (response != null) NotificationTaps.instance.onLocalResponse(response);
  }

  static Future<void> _createChannel() async {
    if (Platform.isAndroid) {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );
    }
  }

  static Future<void> scheduleOnce({
    required int id,
    required String title,
    required String body,
    required DateTime whenLocal,
    NotificationPayload? payload,
  }) async {
    // ensure the id is a valid 32-bit int
    id = id & 0x7FFFFFFF;
    await init();

    try {
      final tzTime = tz.TZDateTime.from(whenLocal, tz.local);
      debugPrint(
        "Notifs: Scheduling #$id for local: $whenLocal -> tz: $tzTime",
      );

      // common details
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.max,
          priority: Priority.max,
          showWhen: true,
          enableVibration: true,
          playSound: true,
          category: AndroidNotificationCategory.reminder,
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          interruptionLevel: InterruptionLevel.critical,
        ),
      );

      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzTime,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: null,
        payload: payload?.encode(),
      );
      debugPrint("Notifs: Scheduled inexact for $id");
    } catch (e, stack) {
      debugPrint("Notifs: Fatal error scheduling $id: $e\n$stack");
    }
  }

  static Future<void> showImmediate({
    required int id,
    required String title,
    required String body,
    NotificationPayload? payload,
  }) async {
    // background-safe init
    await init(isBackground: true);

    debugPrint("Notifs: Showing immediate notification $id");
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      payload: payload?.encode(),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.max,
          priority: Priority.max,
          showWhen: true,
          enableVibration: true,
          playSound: true,
          category: AndroidNotificationCategory.reminder,
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  // utc keeps the hour of a fixed zone when the device zone changes its clock
  static Future<void> scheduleWeekly({
    required int id,
    required String title,
    required String body,
    required DateTime first,
    NotificationPayload? payload,
  }) async {
    await init();
    await _plugin.zonedSchedule(
      id: id & 0x7FFFFFFF,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(first, tz.UTC),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.max,
          priority: Priority.max,
          category: AndroidNotificationCategory.reminder,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: payload?.encode(),
    );
  }

  static Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required DateTime timeLocal,
  }) async {
    // ensure the id is a valid 32-bit int
    id = id & 0x7FFFFFFF;
    await init();
    final now = DateTime.now();
    var first = DateTime(
      now.year,
      now.month,
      now.day,
      timeLocal.hour,
      timeLocal.minute,
    );

    // if the time has already passed today, schedule for tomorrow
    if (first.isBefore(now)) {
      first = DateTime(
        now.year,
        now.month,
        now.day + 1,
        timeLocal.hour,
        timeLocal.minute,
      );
    }

    final tzTime = tz.TZDateTime.from(first, tz.local);
    debugPrint("Notifs: Scheduling daily #$id starting $tzTime");

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tzTime,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.max,
          priority: Priority.max,
          showWhen: true,
          enableVibration: true,
          playSound: true,
          category: AndroidNotificationCategory.reminder,
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // what still waits to ring
  static Future<Set<int>> scheduledIds() async {
    await init();
    final requests = await _plugin.pendingNotificationRequests();
    return {for (final request in requests) request.id};
  }

  static Future<void> cancel(int id) async {
    // ensure the id matches the schedule logic, 32-bit positive int
    id = id & 0x7FFFFFFF;
    debugPrint("Notifs: Cancelling $id");
    await _plugin.cancel(id: id);
  }

  static Future<void> cancelAll() async {
    debugPrint("Notifs: Cancelling ALL");
    await init();
    await _plugin.cancelAll();
  }
}
