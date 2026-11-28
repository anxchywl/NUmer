import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/notifications/push_taps.dart';

typedef _Shown = ({String title, String body, NotificationPayload? payload});

void main() {
  late List<_Shown> shown;
  late List<int> ids;

  setUp(() {
    shown = [];
    ids = [];
  });

  Future<void> show({
    required int id,
    required String title,
    required String body,
    NotificationPayload? payload,
  }) async {
    ids.add(id);
    shown.add((title: title, body: body, payload: payload));
  }

  Future<void> receive(RemoteMessage message) => showForegroundPush(
    message,
    fallbackTitle: () async => 'Nudge',
    show: show,
  );

  test('a foreground push is shown with its own payload', () async {
    await receive(
      const RemoteMessage(
        notification: RemoteNotification(title: 'Hi', body: 'Study'),
        data: {'route': routeTabGroups, 'args': '{"uid":"u1"}'},
      ),
    );

    expect(shown, [
      (
        title: 'Hi',
        body: 'Study',
        payload: const NotificationPayload(routeTabGroups, {'uid': 'u1'}),
      ),
    ]);
    expect(ids.single, inInclusiveRange(0, 99999));
  });

  test('the push and the stored copy of a nudge share an id', () async {
    await receive(
      const RemoteMessage(
        notification: RemoteNotification(title: 'Hi', body: 'Study'),
        data: {'notificationId': '4711'},
      ),
    );
    await showNudge('Hi', 'Study', uid: 'u1', notificationId: 4711, show: show);

    expect(ids, [4711, 4711]);
  });

  test('a push without a title or route uses the fallback title', () async {
    await receive(
      const RemoteMessage(notification: RemoteNotification(body: 'Study')),
    );

    expect(shown, [(title: 'Nudge', body: 'Study', payload: null)]);
  });

  test('a push without a body shows nothing', () async {
    await receive(const RemoteMessage(data: {'route': routeTabGroups}));
    await receive(
      const RemoteMessage(notification: RemoteNotification(title: 'Hi')),
    );

    expect(shown, isEmpty);
  });

  test('a nudge opens groups for its receiver', () async {
    await showNudge('Nudge', 'Study', uid: 'u1', show: show);

    expect(shown, [
      (
        title: 'Nudge',
        body: 'Study',
        payload: const NotificationPayload(routeTabGroups, {'uid': 'u1'}),
      ),
    ]);
  });
}
