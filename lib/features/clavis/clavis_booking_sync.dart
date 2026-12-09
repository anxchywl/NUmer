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
    this.scheduledIds = Notifs.scheduledIds,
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
  final Future<Set<int>> Function() scheduledIds;
  final DateTime Function() now;

  final Set<String> _keeping = {};
  final Set<String> _released = {};

  static String _itemId(String bookingId) => 'clavis:$bookingId';

  Future<void> booked(PianoRoomBooking booking) =>
      _reportingFailures(() => _keep(booking));

  Future<void> released(String bookingId) => _reportingFailures(() async {
    if (!isAccountCurrent()) return;
    _released.add(_itemId(bookingId));
    await store.remove(uid, _itemId(bookingId));
  });

  // a lost answer, another phone or a new sign in leaves upcoming behind the server
  Future<void> weekLoaded(PianoRoomWeek week) =>
      _reportingFailures(() => _match(week));

  // the title and the reminders as they read in the language of this sync
  Future<void> sayAgain() => _reportingFailures(() async {
    if (!isAccountCurrent()) return;
    final items = store
        .upcoming(uid)
        .where((item) => item.kind == UpcomingKind.pianoBooking);
    for (final item in items) {
      if (!_isWanted(item.id)) continue;
      // stored in utc, the evening and the words are of the device's day
      final start = item.startsAt.toLocal();
      await _put(item.id, start);
      await _schedule(item.id, start);
    }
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
    _keeping.add(id);
    try {
      await _list(booking);
      await _schedule(id, _startOf(booking));
    } finally {
      _keeping.remove(id);
    }
  }

  Future<void> _match(PianoRoomWeek week) async {
    if (!isAccountCurrent()) return;
    final held = [
      for (final booking in week.bookings)
        if (booking.status == BookingStatus.confirmed &&
            booking.start.isAfter(now()))
          booking,
    ];
    final heldIds = {for (final booking in held) _itemId(booking.id)};
    final freed = store
        .upcoming(uid)
        .where((item) => _isIn(week, item) && !heldIds.contains(item.id));
    for (final item in freed.toList()) {
      if (!isAccountCurrent()) return;
      await store.remove(uid, item.id);
    }
    for (final booking in held) {
      final id = _itemId(booking.id);
      if (!isAccountCurrent()) return;
      if (!_isWanted(id) && !_released.contains(id)) await _list(booking);
    }
    await _scheduleMissing(held);
  }

  bool _isIn(PianoRoomWeek week, UpcomingItem item) =>
      item.kind == UpcomingKind.pianoBooking &&
      !item.startsAt.isBefore(week.monday) &&
      item.startsAt.isBefore(week.monday.add(const Duration(days: 7)));

  Future<void> _scheduleMissing(List<PianoRoomBooking> held) async {
    final listed = held.where((booking) => _isWanted(_itemId(booking.id)));
    if (listed.isEmpty || !remindersOn()) return;
    final scheduled = await scheduledIds();
    for (final booking in held) {
      final id = _itemId(booking.id);
      if (_keeping.contains(id) || !_isWanted(id) || !remindersOn()) continue;
      await _schedule(id, _startOf(booking), scheduled: scheduled);
    }
  }

  // booking times are in the room's zone, the user reads the device's
  static DateTime _startOf(PianoRoomBooking booking) =>
      DateTime.fromMillisecondsSinceEpoch(booking.start.millisecondsSinceEpoch);

  Future<void> _list(PianoRoomBooking booking) =>
      _put(_itemId(booking.id), _startOf(booking));

  Future<void> _put(String id, DateTime start) => store.put(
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

  Future<void> _schedule(
    String id,
    DateTime start, {
    Set<int> scheduled = const {},
  }) async {
    final time = DateFormat.Hm(localeName).format(start);
    final evening = DateTime(
      start.year,
      start.month,
      start.day - 1,
      _eveningHour,
    );
    final reminders = [
      (at: start.subtract(_reminderLead), body: reminderBody(time)),
      (at: evening, body: eveningBody(time)),
    ];
    for (final (slot, reminder) in reminders.indexed) {
      final isSet = scheduled.contains(
        UpcomingStore.notificationIdOf(id, slot),
      );
      if (!isSet) await _remind(id, slot, reminder.at, reminder.body);
    }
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
