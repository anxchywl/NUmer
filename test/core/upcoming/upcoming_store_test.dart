import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _start = DateTime.utc(2026, 11, 28, 12);

UpcomingItem _item(String id, Duration after, {String title = 'Practice'}) =>
    UpcomingItem(
      id: id,
      moduleId: 'clavis',
      kind: UpcomingKind.pianoBooking,
      title: title,
      startsAt: _start.add(after),
      route: '/module/clavis',
    );

UpcomingStore _store(
  SharedPreferences prefs,
  DateTime Function() now,
  List<int> cancelled,
) => UpcomingStore(
  prefs,
  now: now,
  cancelNotification: (id) async => cancelled.add(id),
);

List<int> _reminders(List<String> ids) => [
  for (final id in ids) ...UpcomingStore.notificationIdsOf(id),
];

void main() {
  late SharedPreferences prefs;
  late DateTime now;
  late UpcomingStore store;
  late int notified;
  late List<int> cancelled;

  Future<void> setUpStore([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    prefs = await SharedPreferences.getInstance();
    now = _start;
    notified = 0;
    cancelled = [];
    store = _store(prefs, () => now, cancelled)..addListener(() => notified++);
  }

  List<String> ids(String uid) => [
    for (final item in store.upcoming(uid)) item.id,
  ];

  setUp(setUpStore);

  test('a put item is returned with every field', () async {
    await store.put('a', _item('1', const Duration(hours: 1)));

    final item = store.upcoming('a').single;
    expect(item.id, '1');
    expect(item.moduleId, 'clavis');
    expect(item.kind, UpcomingKind.pianoBooking);
    expect(item.title, 'Practice');
    expect(item.startsAt, _start.add(const Duration(hours: 1)));
    expect(item.startsAt.isUtc, isTrue);
    expect(item.route, '/module/clavis');
    expect(notified, 1);
  });

  test('a local start time keeps its instant', () async {
    final local = _start.add(const Duration(hours: 1)).toLocal();
    await store.put(
      'a',
      UpcomingItem(
        id: '1',
        moduleId: 'events',
        kind: UpcomingKind.eventReminder,
        title: 'Fair',
        startsAt: local,
        route: '/module/events',
      ),
    );

    expect(store.upcoming('a').single.startsAt.isAtSameMomentAs(local), isTrue);
  });

  test('an item is returned until its start has passed', () async {
    await store.put('a', _item('1', const Duration(hours: 1)));

    now = _start.add(const Duration(hours: 1));
    expect(ids('a'), ['1']);

    now = now.add(const Duration(milliseconds: 1));
    expect(ids('a'), isEmpty);
  });

  test('put drops past items from storage', () async {
    await store.put('a', _item('old', const Duration(hours: 1)));
    await store.put('a', _item('past', const Duration(hours: -1)));
    now = _start.add(const Duration(hours: 2));
    await store.put('a', _item('new', const Duration(hours: 3)));

    final stored = jsonDecode(prefs.getString('upcoming_v1_a')!) as List;
    expect([for (final entry in stored) (entry as Map)['id']], ['new']);
  });

  test('put replaces the item with the same id', () async {
    await store.put('a', _item('1', const Duration(hours: 1)));
    await store.put('a', _item('1', const Duration(hours: 2), title: 'Moved'));

    expect(store.upcoming('a').single.title, 'Moved');
  });

  test('remove removes one item', () async {
    await store.put('a', _item('1', const Duration(hours: 1)));
    await store.put('a', _item('2', const Duration(hours: 2)));
    await store.remove('a', '1');

    expect(ids('a'), ['2']);
    expect(notified, 3);
  });

  test('items come soonest first', () async {
    await store.put('a', _item('later', const Duration(days: 2)));
    await store.put('a', _item('soon', const Duration(hours: 1)));
    await store.put('a', _item('middle', const Duration(days: 1)));

    expect(ids('a'), ['soon', 'middle', 'later']);
  });

  test('one user never sees the items of another', () async {
    await store.put('a', _item('1', const Duration(hours: 1)));

    expect(ids('b'), isEmpty);
  });

  test('clear removes only that user', () async {
    await store.put('a', _item('1', const Duration(hours: 1)));
    await store.put('b', _item('2', const Duration(hours: 1)));
    await store.clear('a');

    expect(prefs.containsKey('upcoming_v1_a'), isFalse);
    expect(ids('b'), ['2']);
    expect(notified, 3);
  });

  test('a stored list survives a new store', () async {
    await store.put('a', _item('1', const Duration(hours: 1)));
    store = _store(prefs, () => now, cancelled);

    expect(ids('a'), ['1']);
  });

  test('a malformed stored entry is skipped', () async {
    final good = _item('good', const Duration(hours: 1)).toJson();
    await setUpStore({
      'upcoming_v1_a': jsonEncode([
        {...good, 'id': 'unknown', 'kind': 'lecture'},
        {...good, 'id': 'missing'}..remove('route'),
        {...good, 'id': 'mistyped', 'startsAt': 'soon'},
        'text',
        good,
      ]),
    });

    expect(ids('a'), ['good']);
  });

  test('remove cancels the reminder of the item', () async {
    await store.put('a', _item('1', const Duration(hours: 1)));
    await store.put('a', _item('2', const Duration(hours: 2)));
    await store.remove('a', '1');

    expect(cancelled, _reminders(['1']));
  });

  test('clear cancels the reminder of every item of that user', () async {
    await store.put('a', _item('1', const Duration(hours: 1)));
    await store.put('a', _item('2', const Duration(hours: 2)));
    await store.put('b', _item('3', const Duration(hours: 1)));
    await store.clear('a');

    expect(cancelled, _reminders(['1', '2']));
  });

  test('put cancels the reminder of an item it drops as past', () async {
    await store.put('a', _item('1', const Duration(hours: 1)));
    now = _start.add(const Duration(hours: 2));
    await store.put('a', _item('2', const Duration(hours: 3)));

    expect(cancelled, _reminders(['1']));
  });

  test('a past event is kept for a year, away from home', () async {
    UpcomingItem event(String id, Duration after) => UpcomingItem(
      id: id,
      moduleId: 'events',
      kind: UpcomingKind.eventReminder,
      title: 'Concert',
      startsAt: _start.add(after),
      route: '/module/events',
    );
    await store.put('a', event('1', const Duration(hours: 1)));
    now = _start.add(const Duration(days: 300));
    await store.put('a', event('2', const Duration(days: 301)));
    expect(ids('a'), ['2']);
    expect(store.contains('a', '1'), isTrue);
    expect(store.contains('b', '1'), isFalse);

    now = _start.add(const Duration(days: 367));
    await store.put('a', event('3', const Duration(days: 368)));
    expect(store.contains('a', '1'), isFalse);
    expect(store.contains('a', '2'), isTrue);
  });

  test('an item stored before it knew its event is still read', () {
    final json = <String, Object>{
      'id': 'events:1',
      'moduleId': 'events',
      'kind': 'eventReminder',
      'title': 'Concert',
      'startsAt': _start.millisecondsSinceEpoch,
      'route': '/module/events',
    };
    expect(UpcomingItem.fromJson(json)!.moduleItem, isNull);
    expect(UpcomingItem.fromJson(json)!.toJson(), json);
    final known = {...json, 'moduleItem': 'token-1'};
    expect(UpcomingItem.fromJson(known)!.moduleItem, 'token-1');
    expect(UpcomingItem.fromJson(known)!.toJson(), known);
  });

  test('a cancelled event stays until its start and is not kept', () async {
    final event = UpcomingItem(
      id: '1',
      moduleId: 'events',
      kind: UpcomingKind.eventReminder,
      title: 'Concert',
      startsAt: _start.add(const Duration(hours: 1)),
      route: '/module/events',
    );
    await store.put('a', event);
    expect(store.upcoming('a').single.isCancelled, isFalse);
    await store.put('a', event.cancelled());
    expect(store.upcoming('a').single.isCancelled, isTrue);

    now = _start.add(const Duration(hours: 2));
    expect(ids('a'), isEmpty);
    await store.put(
      'a',
      UpcomingItem(
        id: '2',
        moduleId: 'events',
        kind: UpcomingKind.eventReminder,
        title: 'Chess',
        startsAt: _start.add(const Duration(hours: 5)),
        route: '/module/events',
      ),
    );
    expect(store.contains('a', '1'), isFalse);
  });

  test('a notification id is a stable positive 32 bit number', () {
    final id = UpcomingStore.notificationIdOf('clavis:b1');

    expect(id, UpcomingStore.notificationIdOf('clavis:b1'));
    expect(id, isNot(UpcomingStore.notificationIdOf('clavis:b2')));
    expect(id, inInclusiveRange(0, 0x7FFFFFFF));
  });
}
