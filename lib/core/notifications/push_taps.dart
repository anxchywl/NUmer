import 'package:firebase_messaging/firebase_messaging.dart';

import 'notification_payload.dart';
import 'notification_taps.dart';
import 'notifications.dart';

typedef ShowNotification =
    Future<void> Function({
      required int id,
      required String title,
      required String body,
      NotificationPayload? payload,
    });

// a tapped push arrives from the background stream or as the launch message
Future<void> startPushTaps() async {
  FirebaseMessaging.onMessageOpenedApp.listen(_addTap);
  final launch = await FirebaseMessaging.instance.getInitialMessage();
  if (launch != null) _addTap(launch);
}

void _addTap(RemoteMessage message) => NotificationTaps.instance.add(
  NotificationPayload.fromPushData(message.data),
);

Future<void> showForegroundPush(
  RemoteMessage message, {
  required Future<String> Function() fallbackTitle,
  ShowNotification show = Notifs.showImmediate,
}) async {
  final notification = message.notification;
  final title = notification?.title ?? await fallbackTitle();
  final body = notification?.body ?? '';
  if (body.isEmpty) return;
  final payload = NotificationPayload.fromPushData(message.data);
  await _show(show, title, body, payload, message.data['notificationId']);
}

Future<void> showNudge(
  String title,
  String body, {
  required String uid,
  Object? notificationId,
  ShowNotification show = Notifs.showImmediate,
}) => _show(
  show,
  title,
  body,
  NotificationPayload(routeTabGroups, {'uid': uid}),
  notificationId,
);

Future<void> _show(
  ShowNotification show,
  String title,
  String body,
  NotificationPayload? payload,
  Object? sharedId,
) {
  // the push and the stored copy of a nudge carry one id, the second replaces the first
  final id =
      int.tryParse('$sharedId') ??
      DateTime.now().millisecondsSinceEpoch.remainder(100000);
  return show(id: id, title: title, body: body, payload: payload);
}
