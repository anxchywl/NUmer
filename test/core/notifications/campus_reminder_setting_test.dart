import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/core/notifications/campus_reminder_setting.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';

void main() {
  late SharedPreferences prefs;
  late UpcomingStore upcoming;
  late CampusReminderSetting setting;
  late List<int> cancelled;
  late DateTime now;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    cancelled = [];
    now = DateTime.utc(2026, 11, 28);
    upcoming = UpcomingStore(
      prefs,
      now: () => now,
      cancelNotification: (id) async => cancelled.add(id),
    );
    setting = CampusReminderSetting(prefs, upcoming: upcoming);
  });

  UpcomingItem item(String id, String moduleId, Duration after) => UpcomingItem(
    id: id,
    moduleId: moduleId,
    kind: moduleId == 'clavis'
        ? UpcomingKind.pianoBooking
        : UpcomingKind.eventReminder,
    title: id,
    startsAt: now.add(after),
    route: '/module/$moduleId',
  );

  test('events left to telegram are quiet until they are taken back', () async {
    final asked = <bool>[];
    setting = CampusReminderSetting(
      prefs,
      upcoming: upcoming,
      remindAgain: (uid, isOn) async => asked.add(isOn()),
    );
    for (final module in ['events', 'clavis']) {
      await upcoming.put('u1', item('$module:1', module, Duration(hours: 3)));
    }

    await setting.leaveEventsToTelegram('u1', true);
    await setting.leaveEventsToTelegram('u1', true);
    expect(cancelled, UpcomingStore.notificationIdsOf('events:1'));
    expect(setting.remindsOfEvents('u1'), isFalse);
    expect(setting.remindsOfEvents('u2'), isTrue);

    // campus reminders off and on again do not bring them back
    await setting.set('u1', false);
    await setting.set('u1', true);
    expect(asked, [false]);

    await setting.leaveEventsToTelegram('u1', false);
    expect(asked, [false, true]);
    expect(setting.remindsOfEvents('u1'), isTrue);
  });

  test('a new language is told once and stays for the account', () async {
    final said = <(String, String)>[];
    CampusReminderSetting make() => CampusReminderSetting(
      prefs,
      upcoming: upcoming,
      sayAgain: (uid, language) async => said.add((uid, language)),
    );
    setting = make();
    await Future.wait([setting.speak('u1', 'en'), setting.speak('u1', 'en')]);
    await make().speak('u1', 'en');
    await setting.speak('u1', 'ru');
    expect(said, [('u1', 'en'), ('u1', 'ru')]);

    // nothing is planned while they are off
    await setting.set('u1', false);
    await setting.speak('u1', 'kk');
    expect(said, hasLength(2));
  });

  test('campus reminders default to on', () {
    expect(setting.isOn('u1'), isTrue);
  });

  test('campus reminders persist per account and notify listeners', () async {
    final changes = <bool>[];
    setting.addListener(() => changes.add(setting.isOn('u1')));

    await setting.set('u1', false);
    expect(prefs.getBool('notifications_campus_v1_u1'), isFalse);
    final restored = CampusReminderSetting(prefs, upcoming: upcoming);
    expect(restored.isOn('u1'), isFalse);
    expect(restored.isOn('u2'), isTrue);
    expect(changes, [false]);
  });

  test(
    'turning off cancels every stored campus item for that account',
    () async {
      await upcoming.put(
        'u1',
        item('clavis:1', 'clavis', const Duration(hours: 1)),
      );
      await upcoming.put(
        'u1',
        item('events:1', 'events', const Duration(hours: 3)),
      );
      await upcoming.put(
        'u1',
        item('other:1', 'other', const Duration(hours: 3)),
      );
      await upcoming.put(
        'u2',
        item('events:2', 'events', const Duration(hours: 3)),
      );
      final stored = prefs.getString('upcoming_v1_u1');
      now = now.add(const Duration(hours: 2));

      await setting.set('u1', false);

      expect(
        cancelled,
        unorderedEquals([
          ...UpcomingStore.notificationIdsOf('clavis:1'),
          ...UpcomingStore.notificationIdsOf('events:1'),
          ...UpcomingStore.notificationIdsOf(pianoOpeningReminder),
        ]),
      );
      expect(prefs.getString('upcoming_v1_u1'), stored);
      expect(upcoming.upcoming('u2').single.id, 'events:2');

      cancelled.clear();
      await setting.set('u1', true);

      expect(setting.isOn('u1'), isTrue);
      expect(cancelled, isEmpty);
    },
  );

  test('turning on asks for the reminders of what is kept', () async {
    final asked = <(String, bool)>[];
    setting = CampusReminderSetting(
      prefs,
      upcoming: upcoming,
      remindAgain: (uid, isOn) async => asked.add((uid, isOn())),
    );
    await setting.set('u1', false);
    expect(asked, isEmpty);
    await setting.set('u1', true);
    expect(asked, [('u1', true)]);

    await setting.set('u1', false);
    await setting.setPianoOpening('u1', true);
    expect(asked, hasLength(2));
  });

  test('the piano opening reminder goes with the campus reminders', () async {
    expect(setting.isPianoOpeningOn('u1'), isFalse);
    await setting.setPianoOpening('u1', true);
    expect(setting.isPianoOpeningOn('u1'), isTrue);
    expect(setting.isPianoOpeningOn('u2'), isFalse);

    await setting.set('u1', false);
    expect(setting.isPianoOpeningOn('u1'), isFalse);
    expect(cancelled, UpcomingStore.notificationIdsOf(pianoOpeningReminder));
    await setting.set('u1', true);
    expect(setting.isPianoOpeningOn('u1'), isFalse);
  });

  test('asking for the opening switches campus reminders on', () async {
    await setting.set('u1', false);
    await setting.setPianoOpening('u1', true);
    expect(setting.isOn('u1'), isTrue);
    expect(setting.isPianoOpeningOn('u1'), isTrue);
  });
}
