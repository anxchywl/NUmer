import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/clavis/clavis_opening_reminder.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _opening = DateTime.utc(2026, 12, 27, 16);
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
      firstOpening: () => _opening,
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
    expect(scheduled.single.first, _opening);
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

  test('another account changes nothing', () async {
    final bell = reminder();
    isCurrent = false;
    await bell.set(true);
    expect(bell.value, isFalse);
    expect(scheduled, isEmpty);
  });
}
