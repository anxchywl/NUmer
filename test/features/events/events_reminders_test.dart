import 'dart:async';

import 'package:events_feature/events_host.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:numer_app/core/notifications/notification_payload.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/events/events_reminders.dart';
import 'package:numer_app/l10n/app_localizations_en.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _Notification = ({
  int id,
  String title,
  String body,
  DateTime at,
  NotificationPayload? payload,
});

final _now = DateTime(2026, 11, 28, 12);
const _eventId = 41;
const _itemId = 'events:41';

final _ids = UpcomingStore.notificationIdsOf(_itemId);

EventReminder _eventIn(Duration duration) => _eventAt(_now.add(duration));

EventReminder _eventAt(DateTime start) => EventReminder(
  eventId: _eventId,
  publicToken: 'public-token',
  title: 'Campus concert',
  startsAt: start.toUtc(),
);

void main() {
  late UpcomingStore store;
  late UpcomingEventsReminders reminders;
  late List<_Notification> scheduled;
  late List<int> cancelled;
  late bool current;
  late bool remindersOn;
  Completer<void>? scheduling;

  setUpAll(() => initializeDateFormatting('en'));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    scheduled = [];
    cancelled = [];
    current = true;
    remindersOn = true;
    scheduling = null;
    store = UpcomingStore(
      await SharedPreferences.getInstance(),
      now: () => _now,
      cancelNotification: (id) async => cancelled.add(id),
    );
    reminders = UpcomingEventsReminders(
      uid: 'u1',
      isAccountCurrent: () => current,
      remindersOn: () => remindersOn,
      store: store,
      l10n: AppLocalizationsEn(),
      now: () => _now,
      scheduleReminder:
          ({
            required id,
            required title,
            required body,
            required whenLocal,
            payload,
          }) async {
            await scheduling?.future;
            scheduled.add((
              id: id,
              title: title,
              body: body,
              at: whenLocal,
              payload: payload,
            ));
          },
    );
  });

  test('setting an event adds one upcoming item and one reminder', () async {
    final event = _eventIn(const Duration(hours: 3));
    await reminders.set(event);

    final item = store.upcoming('u1').single;
    expect(item.id, _itemId);
    expect(item.moduleId, 'events');
    expect(item.kind, UpcomingKind.eventReminder);
    expect(item.route, '/module/events');
    expect(item.title, event.title);
    expect(item.moduleItem, 'public-token');
    expect(item.startsAt, event.startsAt);
    final notification = scheduled.single;
    expect(notification.id, UpcomingStore.notificationIdOf(_itemId));
    expect(notification.title, event.title);
    expect(
      notification.payload,
      const NotificationPayload('/module/events', {
        'eventToken': 'public-token',
        'uid': 'u1',
      }),
    );
    final startLocal = event.startsAt.toLocal();
    expect(notification.at, startLocal.subtract(const Duration(hours: 1)));
    expect(
      notification.body,
      'Campus concert starts at ${DateFormat.Hm('en').format(startLocal)}.',
    );
  });

  test('an event starting in 30 minutes adds only an upcoming item', () async {
    await reminders.set(_eventIn(const Duration(minutes: 30)));

    expect(store.upcoming('u1').single.id, _itemId);
    expect(scheduled, isEmpty);
  });

  test('an event is kept without scheduling when reminders are off', () async {
    remindersOn = false;
    await reminders.set(_eventIn(const Duration(hours: 3)));

    expect(store.upcoming('u1').single.id, _itemId);
    expect(reminders.isSet(_eventId), isTrue);
    expect(scheduled, isEmpty);
  });

  test('turning reminders off during scheduling keeps the event', () async {
    scheduling = Completer<void>();
    final pending = reminders.set(_eventIn(const Duration(hours: 3)));
    await pumpEventQueue();

    remindersOn = false;
    scheduling!.complete();
    await pending;

    expect(store.upcoming('u1').single.id, _itemId);
    expect(cancelled, _ids);
  });

  test(
    'moving an event within the hour cancels the old notification',
    () async {
      await reminders.set(_eventIn(const Duration(hours: 3)));
      final moved = _eventIn(const Duration(minutes: 30));
      await reminders.set(moved);

      expect(store.upcoming('u1').single.startsAt, moved.startsAt);
      expect(cancelled, _ids);
    },
  );

  test('an event reminds the evening before, that morning and an hour '
      'before', () async {
    await reminders.set(_eventAt(DateTime(2026, 12, 1, 15)));

    expect(
      {for (final one in scheduled) one.at},
      {
        DateTime(2026, 11, 30, 18),
        DateTime(2026, 12, 1, 9),
        DateTime(2026, 12, 1, 14),
      },
    );
    expect([for (final one in scheduled) one.id], _ids);
    expect(_ids.toSet(), hasLength(3));
    for (final one in scheduled) {
      expect(one.body.contains('tomorrow'), one.at.day == 30);
    }
  });

  test('a morning event has no reminder that morning at nine', () async {
    await reminders.set(_eventAt(DateTime(2026, 12, 1, 10)));
    expect(
      [for (final one in scheduled) one.at],
      [DateTime(2026, 12, 1, 9), DateTime(2026, 11, 30, 18)],
    );
  });

  test('a moved event drops the reminders of the old start', () async {
    await reminders.set(_eventAt(DateTime(2026, 12, 1, 15)));
    scheduled.clear();
    await reminders.set(_eventAt(DateTime(2026, 11, 28, 15)));
    expect(cancelled, _ids);
    expect(scheduled.single.at, DateTime(2026, 11, 28, 14));
  });

  test('clearing removes the item and cancels its notification', () async {
    expect(reminders.isSet(_eventId), isFalse);
    await reminders.set(_eventIn(const Duration(hours: 3)));
    expect(reminders.isSet(_eventId), isTrue);

    await reminders.clear(_eventId);

    expect(reminders.isSet(_eventId), isFalse);
    expect(store.upcoming('u1'), isEmpty);
    expect(cancelled, _ids);
  });

  test('a cancelled event keeps its row and loses its reminders', () async {
    final event = _eventIn(const Duration(hours: 3));
    await reminders.set(event);
    await reminders.markCancelled(_eventId);

    final item = store.upcoming('u1').single;
    expect(item.isCancelled, isTrue);
    expect(item.moduleItem, 'public-token');
    expect(item.startsAt, event.startsAt);
    expect(cancelled, _ids);
    expect(reminders.kept[_eventId]!.isCancelled, isTrue);
  });

  test('an event that comes back is reminded of again', () async {
    await reminders.set(_eventIn(const Duration(hours: 3)));
    await reminders.markCancelled(_eventId);
    scheduled.clear();
    await reminders.set(_eventIn(const Duration(hours: 4)));

    expect(store.upcoming('u1').single.isCancelled, isFalse);
    expect(scheduled, hasLength(1));
  });

  test('an answer taken back meanwhile is not cancelled', () async {
    await reminders.set(_eventIn(const Duration(hours: 3)));
    unawaited(reminders.clear(_eventId));
    await reminders.markCancelled(_eventId);

    expect(store.upcoming('u1'), isEmpty);
  });

  test('kept lists the events of this account only', () async {
    final event = _eventIn(const Duration(hours: 3));
    await reminders.set(event);
    await store.put(
      'u1',
      UpcomingItem(
        id: 'clavis:7',
        moduleId: 'clavis',
        kind: UpcomingKind.pianoBooking,
        title: 'Piano room',
        startsAt: event.startsAt,
        route: '/module/clavis',
      ),
    );
    expect(reminders.kept.keys, [_eventId]);
    expect(reminders.kept[_eventId]!.title, event.title);
    expect(reminders.kept[_eventId]!.publicToken, 'public-token');
    expect(reminders.kept[_eventId]!.startsAt, event.startsAt);

    current = false;
    expect(reminders.kept, isEmpty);
  });

  group('campus reminders on again', () {
    final event = _eventAt(DateTime(2026, 12, 1, 15));

    setUp(() async {
      await reminders.set(event);
      remindersOn = false;
      await store.cancelRemindersForModules('u1', {'events'});
      scheduled.clear();
      cancelled.clear();
      remindersOn = true;
    });

    test('bring back the reminders of an event ahead', () async {
      final before = store.upcoming('u1').single.toJson();
      await reminders.remindAgain();

      expect(
        {for (final one in scheduled) one.at},
        {
          DateTime(2026, 11, 30, 18),
          DateTime(2026, 12, 1, 9),
          DateTime(2026, 12, 1, 14),
        },
      );
      expect(scheduled.first.title, event.title);
      expect(scheduled.first.payload!.args, {
        'eventToken': 'public-token',
        'uid': 'u1',
      });
      expect(store.upcoming('u1').single.toJson(), before);
    });

    test('leave out a cancelled event', () async {
      await reminders.markCancelled(_eventId);
      await reminders.remindAgain();
      expect(scheduled, isEmpty);
    });

    test('leave out an event that has passed', () async {
      await reminders.clear(_eventId);
      await reminders.set(_eventAt(DateTime(2026, 11, 27, 15)));
      await reminders.remindAgain();
      expect(scheduled, isEmpty);
    });

    test('remind of an event kept without a token', () async {
      final item = store.upcoming('u1').single;
      await store.put(
        'u1',
        UpcomingItem(
          id: item.id,
          moduleId: item.moduleId,
          kind: item.kind,
          title: item.title,
          startsAt: item.startsAt,
          route: item.route,
        ),
      );
      await reminders.remindAgain();
      expect(scheduled, hasLength(3));
      expect(scheduled.first.payload!.args, {'uid': 'u1'});
    });

    test('leave none behind when switched off meanwhile', () async {
      scheduling = Completer<void>();
      final pending = reminders.remindAgain();
      await pumpEventQueue();
      remindersOn = false;
      scheduling!.complete();
      await pending;
      expect(cancelled, _ids);
    });

    test('do nothing for another account', () async {
      current = false;
      await reminders.remindAgain();
      expect(scheduled, isEmpty);
    });
  });

  test('isSet reflects changes made directly in the store', () async {
    await reminders.set(_eventIn(const Duration(minutes: 30)));
    await store.clear('u1');

    expect(reminders.isSet(_eventId), isFalse);
  });

  test('callbacks after an account change do not write', () async {
    await reminders.set(_eventIn(const Duration(minutes: 30)));
    current = false;
    await reminders.clear(_eventId);
    await reminders.set(_eventIn(const Duration(hours: 3)));

    expect(reminders.isSet(_eventId), isFalse);
    expect(
      store.upcoming('u1').single.startsAt,
      _now.add(const Duration(minutes: 30)).toUtc(),
    );
    expect(scheduled, isEmpty);
    expect(cancelled, isEmpty);
  });

  test('a sign out during scheduling leaves no notification behind', () async {
    scheduling = Completer<void>();
    final setting = reminders.set(_eventIn(const Duration(hours: 3)));
    await pumpEventQueue();
    current = false;
    await store.clear('u1');
    cancelled.clear();
    scheduling!.complete();
    await setting;

    expect(store.upcoming('u1'), isEmpty);
    expect(cancelled, _ids);
  });
}
