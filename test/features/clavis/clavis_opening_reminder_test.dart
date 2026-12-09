import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/clavis/clavis_opening_reminder.dart';
import 'package:piano_room_feature/piano_room_feature.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

final _ring = DateTime.utc(2026, 12, 27, 15, 55);
final _id = UpcomingStore.notificationIdOf(pianoOpeningReminder);

void main() {
  late CampusReminderSetting setting;
  late List<int> cancelled;
  late List<({int id, DateTime first, NotificationPayload? payload})> scheduled;
  late List<Object> errors;
  late int asked;
  late bool isCurrent;
  PlatformException? scheduleFailure;
  Completer<void>? scheduling;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    cancelled = [];
    scheduled = [];
    errors = [];
    asked = 0;
    isCurrent = true;
    scheduleFailure = null;
    scheduling = null;
    setting = CampusReminderSetting(
      prefs,
      upcoming: UpcomingStore(
        prefs,
        cancelNotification: (id) async => cancelled.add(id),
      ),
    );
  });

  ClavisOpeningReminder reminder() {
    final reminder = ClavisOpeningReminder(
      uid: 'u1',
      isAccountCurrent: () => isCurrent,
      setting: setting,
      title: 'Piano room',
      body: 'Open',
      firstRing: () => _ring,
      askPermission: () async => asked++,
      reportError: (error, _) => errors.add(error),
      schedule:
          ({
            required id,
            required title,
            required body,
            required first,
            payload,
          }) async {
            await scheduling?.future;
            final failure = scheduleFailure;
            if (failure != null) throw failure;
            scheduled.add((id: id, first: first, payload: payload));
          },
    );
    addTearDown(reminder.dispose);
    return reminder;
  }

  test('the bell schedules the opening and is remembered', () async {
    final bell = reminder();
    expect(bell.value, isFalse);
    await bell.set(true);
    expect(bell.value, isTrue);
    expect(asked, 1);
    expect(scheduled.single.id, _id);
    expect(scheduled.single.first, _ring);
    expect(scheduled.single.payload?.route, '/module/clavis');
    expect(scheduled.single.payload?.args, {'uid': 'u1'});
    expect(reminder().value, isTrue);
  });

  test('turning it off cancels the opening', () async {
    final bell = reminder();
    await bell.set(true);
    await bell.set(false);
    expect(bell.value, isFalse);
    expect(cancelled, contains(_id));
    expect(reminder().value, isFalse);
  });

  test('of two quick taps the last one decides', () async {
    final bell = reminder();
    scheduling = Completer<void>();
    final on = bell.set(true);
    final off = bell.set(false);
    scheduling!.complete();
    await Future.wait([on, off]);
    expect(setting.isPianoOpeningOn('u1'), isFalse);
    expect(cancelled, contains(_id));
  });

  test('a sign out during scheduling leaves no reminder', () async {
    final bell = reminder();
    scheduling = Completer<void>();
    final on = bell.set(true);
    await pumpEventQueue();
    isCurrent = false;
    scheduling!.complete();
    await on;
    expect(cancelled, contains(_id));
    expect(setting.isPianoOpeningOn('u1'), isFalse);
  });

  test('a bell that cannot ring goes off and is reported', () async {
    scheduleFailure = PlatformException(code: 'denied');
    final bell = reminder();
    await bell.set(true);
    expect(bell.value, isFalse);
    expect(errors, [scheduleFailure]);
    expect(setting.isPianoOpeningOn('u1'), isFalse);
  });

  test('the bell goes off with the campus reminders', () async {
    final bell = reminder();
    await bell.set(true);
    var changes = 0;
    bell.addListener(() => changes++);

    await setting.set('u1', false);

    expect(bell.value, isFalse);
    expect(changes, 1);
  });

  test('the bell turns campus reminders on and stays on', () async {
    await setting.set('u1', false);
    final bell = reminder();
    final seen = <bool>[];
    bell.addListener(() => seen.add(bell.value));

    await bell.set(true);

    expect(setting.isOn('u1'), isTrue);
    expect(seen, [true]);
  });

  test('another account changes nothing', () async {
    final bell = reminder();
    isCurrent = false;
    await bell.set(true);
    expect(bell.value, isFalse);
    expect(scheduled, isEmpty);
  });

  test('the bell rings five minutes before the next opening', () {
    tzdata.initializeTimeZones();
    final policy = PianoRoomPolicy(location: tz.getLocation('Asia/Almaty'));
    final first = policy.date(2026, 12, 27, 20, 55);
    final second = policy.date(2027, 1, 3, 20, 55);
    for (final (now, ring) in [
      (policy.date(2026, 12, 23, 12), first),
      (policy.date(2026, 12, 27, 20, 54), first),
      (policy.date(2026, 12, 27, 20, 55), second),
      (policy.date(2026, 12, 27, 21, 30), second),
      (policy.date(2026, 12, 28), second),
    ]) {
      expect(nextOpeningRing(policy, now), ring, reason: '$now');
    }
  });
}
