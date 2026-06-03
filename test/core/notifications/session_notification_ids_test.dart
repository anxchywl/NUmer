import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/notifications/session_notification_ids.dart';

void main() {
  // a changed value would leave already scheduled notifications uncancellable
  test('the id of a session notification never changes', () {
    expect(sessionNotificationId('timer', 'c1'), 71001960);
  });
}
