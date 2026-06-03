import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/notifications/notification_taps.dart';

void main() {
  late NotificationTaps taps;
  late int notified;

  setUp(() {
    notified = 0;
    taps = NotificationTaps()..addListener(() => notified++);
  });

  test('a tap without a payload is ignored', () {
    taps.add(null);

    expect(notified, 0);
    expect(taps.take(), isNull);
  });

  test('only the latest tap is kept and taken once', () {
    taps.add(const NotificationPayload(routeTabHome));
    taps.add(const NotificationPayload(routeTabStudy));

    expect(notified, 2);
    expect(taps.take(), const NotificationPayload(routeTabStudy));
    expect(taps.take(), isNull);
  });

  test('clearing drops the waiting tap', () {
    taps.add(const NotificationPayload(routeTabHome));
    taps.clear();

    expect(taps.take(), isNull);
  });

  test('a local response is decoded', () {
    taps.onLocalResponse(
      NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotification,
        payload: const NotificationPayload(routeTabGroups).encode(),
      ),
    );

    expect(taps.take(), const NotificationPayload(routeTabGroups));
  });
}
