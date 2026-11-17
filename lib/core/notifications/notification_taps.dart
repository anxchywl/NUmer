import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'notification_payload.dart';

// holds the latest tap until the shell is there to open its screen
class NotificationTaps extends ChangeNotifier {
  static final instance = NotificationTaps();

  NotificationPayload? _pending;

  void add(NotificationPayload? payload) {
    if (payload == null) return;
    _pending = payload;
    notifyListeners();
  }

  NotificationPayload? take() {
    final payload = _pending;
    _pending = null;
    return payload;
  }

  void clear() => _pending = null;

  void onLocalResponse(NotificationResponse response) =>
      add(NotificationPayload.decode(response.payload));
}
