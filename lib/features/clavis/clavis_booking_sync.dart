import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:piano_room_feature/piano_room_feature.dart';

import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/notifications/notifications.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';

const _reminderLead = Duration(minutes: 30);
const _eveningHour = 18;

// callbacks can arrive after the module closed, so each one checks the account
class ClavisBookingSync {
  ClavisBookingSync({
    required this.uid,
    required this.isAccountCurrent,
    required this.remindersOn,
    required this.store,
    required this.title,
    required this.reminderBody,
    required this.eveningBody,
    required this.localeName,
    required this.reportError,
    this.scheduleReminder = Notifs.scheduleOnce,
    this.now = DateTime.now,
  });

  final String uid;
  final bool Function() isAccountCurrent;
  final bool Function() remindersOn;
  final UpcomingStore store;
  final String title;
  final String Function(String time) reminderBody;
  final String Function(String time) eveningBody;
  final String localeName;
  final void Function(Object error, StackTrace stack) reportError;
  final Future<void> Function({
    required int id,
    required String title,
    required String body,
    required DateTime whenLocal,
    NotificationPayload? payload,
  })
  scheduleReminder;
  final DateTime Function() now;

  static String _itemId(String bookingId) => 'clavis:$bookingId';

  Future<void> booked(PianoRoomBooking booking) =>
      _reportingFailures(() => _keep(booking));

  Future<void> released(String bookingId) => _reportingFailures(() async {
    if (!isAccountCurrent()) return;
    await store.remove(uid, _itemId(bookingId));
  });

  // the feature drops these futures, so a platform failure ends here
  Future<void> _reportingFailures(Future<void> Function() change) async {
    try {
      await change();
    } on PlatformException catch (error, stack) {
      reportError(error, stack);
    }
  }

  Future<void> _keep(PianoRoomBooking booking) async {
    if (!isAccountCurrent()) return;
    final id = _itemId(booking.id);
    // booking times are in the room's zone, the user reads the device's
    final start = DateTime.fromMillisecondsSinceEpoch(
      booking.start.millisecondsSinceEpoch,
    );
    await store.put(
      uid,
      UpcomingItem(
        id: id,
        moduleId: 'clavis',
        kind: UpcomingKind.pianoBooking,
        title: title,
        startsAt: start,
        route: '/module/clavis',
      ),
    );
    final time = DateFormat.Hm(localeName).format(start);
    final evening = DateTime(
      start.year,
      start.month,
      start.day - 1,
      _eveningHour,
    );
    await _remind(id, 0, start.subtract(_reminderLead), reminderBody(time));
    await _remind(id, 1, evening, eveningBody(time));
    // a release, sign out or settings change can cancel before scheduling finishes
    if (!_isWanted(id)) {
      await store.remove(uid, id);
    } else if (!remindersOn()) {
      await store.cancelReminder(id);
    }
  }

  Future<void> _remind(String id, int slot, DateTime at, String body) async {
    if (!at.isAfter(now()) || !_isWanted(id) || !remindersOn()) return;
    await scheduleReminder(
      id: UpcomingStore.notificationIdOf(id, slot),
      title: title,
      body: body,
      whenLocal: at,
      payload: NotificationPayload(moduleRoute('clavis'), {'uid': uid}),
    );
  }

  bool _isWanted(String id) =>
      isAccountCurrent() && store.upcoming(uid).any((item) => item.id == id);
}
