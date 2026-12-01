import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';

void main() {
  test('an encoded payload decodes to an equal one', () {
    for (final payload in [
      const NotificationPayload(routeTabStudy),
      NotificationPayload(moduleRoute('events'), const {'eventToken': 't'}),
    ]) {
      final decoded = NotificationPayload.decode(payload.encode());
      expect(decoded, payload);
      expect(decoded.hashCode, payload.hashCode);
    }
  });

  test('payloads with different routes or arguments differ', () {
    const payload = NotificationPayload('/module/events', {'eventToken': 'a'});

    expect(
      payload,
      isNot(const NotificationPayload('/module/events', {'eventToken': 'b'})),
    );
    expect(payload, isNot(const NotificationPayload('/module/events')));
  });

  for (final raw in [
    null,
    '',
    '1700000000000_42',
    '{"args":{}}',
    '{"route":"tab"}',
    '{"route":7}',
    '{"route":"/tab/home","args":"x"}',
    '{"route":"/tab/home","args":{"a":1}}',
    '["/tab/home"]',
    '12',
  ]) {
    test('$raw is not a payload', () {
      expect(NotificationPayload.decode(raw), isNull);
    });
  }

  test('push data without arguments is a payload', () {
    expect(
      NotificationPayload.fromPushData({'route': routeTabGroups, 'type': 'x'}),
      const NotificationPayload(routeTabGroups),
    );
  });

  test('push arguments arrive as json text', () {
    expect(
      NotificationPayload.fromPushData({
        'route': '/module/events',
        'args': '{"eventToken":"t"}',
      }),
      const NotificationPayload('/module/events', {'eventToken': 't'}),
    );
  });

  test('push data of another shape is not a payload', () {
    for (final data in <Map<String, dynamic>>[
      {},
      {'route': 'tab'},
      {'route': routeTabHome, 'args': 'x'},
      {'route': routeTabHome, 'args': '[]'},
      {
        'route': routeTabHome,
        'args': {'a': 'b'},
      },
    ]) {
      expect(NotificationPayload.fromPushData(data), isNull, reason: '$data');
    }
  });
}
