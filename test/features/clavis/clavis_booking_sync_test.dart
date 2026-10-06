import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/clavis/clavis_booking_sync.dart';
import 'package:piano_room_feature/piano_room_feature.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

typedef _Reminder = ({
  int id,
  String title,
  String body,
  DateTime whenLocal,
  NotificationPayload? payload,
});

final _now = DateTime(2026, 11, 28, 12);
final _itemId = 'clavis:b1';

void main() {
  late UpcomingStore store;
  late List<int> cancelled;
  late List<_Reminder> reminders;
  late bool current;
  late bool remindersOn;
  late List<Object> errors;
  PlatformException? cancelFailure;
  Completer<void>? scheduling;

  setUpAll(() async {
    tzdata.initializeTimeZones();
    await initializeDateFormatting('en');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    cancelled = [];
    reminders = [];
    current = true;
    remindersOn = true;
    scheduling = null;
    errors = [];
    cancelFailure = null;
    store = UpcomingStore(
      await SharedPreferences.getInstance(),
      now: () => _now,
      cancelNotification: (id) async {
        final failure = cancelFailure;
        if (failure != null) throw failure;
        cancelled.add(id);
      },
    );
  });

  ClavisBookingSync sync() => ClavisBookingSync(
    uid: 'u1',
    isAccountCurrent: () => current,
    remindersOn: () => remindersOn,
    store: store,
    title: 'Piano room',
    reminderBody: (time) => 'starts at $time',
    eveningBody: (time) => 'tomorrow at $time',
    localeName: 'en',
    reportError: (error, _) => errors.add(error),
    scheduleReminder:
        ({
          required int id,
          required String title,
          required String body,
          required DateTime whenLocal,
          NotificationPayload? payload,
        }) async {
          await scheduling?.future;
          reminders.add((
            id: id,
            title: title,
            body: body,
            whenLocal: whenLocal,
            payload: payload,
          ));
        },
    now: () => _now,
  );

  // the package reports times in the room's zone, not the device's
  PianoRoomBooking booking(Duration after) {
    final start = tz.TZDateTime.from(
      _now.add(after),
      tz.getLocation('Asia/Almaty'),
    );
    return PianoRoomBooking(
      id: 'b1',
      slotId: 's1',
      studentId: 'u1',
      start: start,
      end: start.add(const Duration(hours: 1)),
    );
  }

  test('a booking becomes an upcoming item with one reminder', () async {
    await sync().booked(booking(const Duration(hours: 3)));

    final item = store.upcoming('u1').single;
    expect(item.id, _itemId);
    expect(item.moduleId, 'clavis');
    expect(item.kind, UpcomingKind.pianoBooking);
    expect(item.title, 'Piano room');
    expect(item.route, '/module/clavis');
    expect(
      item.startsAt.isAtSameMomentAs(_now.add(const Duration(hours: 3))),
      isTrue,
    );
    final reminder = reminders.single;
    expect(reminder.id, UpcomingStore.notificationIdOf(_itemId));
    expect(reminder.title, 'Piano room');
    expect(reminder.body, 'starts at 15:00');
    expect(reminder.whenLocal, DateTime(2026, 11, 28, 14, 30));
    expect(reminder.whenLocal.isUtc, isFalse);
    expect(
      reminder.payload,
      const NotificationPayload('/module/clavis', {'uid': 'u1'}),
    );
    expect(cancelled, isEmpty);
  });

  test('a later booking also reminds the evening before', () async {
    await sync().booked(booking(const Duration(days: 2)));

    expect(
      [for (final one in reminders) (one.id, one.whenLocal, one.body)],
      [
        (
          UpcomingStore.notificationIdOf(_itemId),
          DateTime(2026, 11, 30, 11, 30),
          'starts at 12:00',
        ),
        (
          UpcomingStore.notificationIdOf(_itemId, 1),
          DateTime(2026, 11, 29, 18),
          'tomorrow at 12:00',
        ),
      ],
    );
  });

  test('a booking starting soon gets no reminder', () async {
    await sync().booked(booking(const Duration(minutes: 20)));

    expect(store.upcoming('u1'), hasLength(1));
    expect(reminders, isEmpty);
  });

  test('a booking is kept without scheduling when reminders are off', () async {
    remindersOn = false;
    await sync().booked(booking(const Duration(hours: 3)));

    expect(store.upcoming('u1').single.id, _itemId);
    expect(reminders, isEmpty);
  });

  test('turning reminders off during scheduling keeps the booking', () async {
    scheduling = Completer<void>();
    final pending = sync().booked(booking(const Duration(hours: 3)));
    await pumpEventQueue();

    remindersOn = false;
    scheduling!.complete();
    await pending;

    expect(store.upcoming('u1').single.id, _itemId);
    expect(cancelled, contains(reminders.single.id));
  });

  test('a release removes the item and cancels its reminder', () async {
    final bookings = sync();
    await bookings.booked(booking(const Duration(hours: 3)));
    await bookings.released('b1');

    expect(store.upcoming('u1'), isEmpty);
    expect(cancelled, contains(reminders.single.id));
  });

  test('a failed cancel is reported, not thrown', () async {
    final bookings = sync();
    await bookings.booked(booking(const Duration(hours: 3)));
    cancelFailure = PlatformException(code: 'unavailable');
    await bookings.released('b1');

    expect(errors, [cancelFailure]);
    expect(store.upcoming('u1'), isEmpty);
  });

  test('a booking reported after the account changed is dropped', () async {
    final bookings = sync();
    current = false;
    await bookings.booked(booking(const Duration(hours: 3)));

    expect(store.upcoming('u1'), isEmpty);
    expect(reminders, isEmpty);
  });

  test('a release reported after the account changed writes nothing', () async {
    final bookings = sync();
    await bookings.booked(booking(const Duration(hours: 3)));
    current = false;
    await bookings.released('b1');

    expect(store.upcoming('u1'), hasLength(1));
    expect(cancelled, isEmpty);
  });

  test('a sign out while the reminder is set takes it down', () async {
    scheduling = Completer<void>();
    final pending = sync().booked(booking(const Duration(hours: 3)));
    await pumpEventQueue();
    current = false;
    await store.clear('u1');
    cancelled.clear();
    scheduling!.complete();
    await pending;

    expect(store.upcoming('u1'), isEmpty);
    expect(cancelled, contains(reminders.single.id));
  });

  test('a release while the reminder is set takes it down', () async {
    scheduling = Completer<void>();
    final bookings = sync();
    final pending = bookings.booked(booking(const Duration(hours: 3)));
    await pumpEventQueue();
    await bookings.released('b1');
    cancelled.clear();
    scheduling!.complete();
    await pending;

    expect(cancelled, contains(reminders.single.id));
  });
}
