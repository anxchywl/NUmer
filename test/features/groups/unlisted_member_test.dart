import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/features/groups/data/unlisted_member.dart';
import 'package:numer_app/features/groups/groups.dart';

import '../../time_zones/session_storage.dart';
import 'groups_harness.dart';

LocalCourse _course(
  String id, {
  bool isHidden = false,
  bool isDeleted = false,
}) => LocalCourse(
  id: id,
  uid: 'me',
  updatedAtMs: 0,
  name: id,
  day: '',
  start: '',
  end: '',
  colorValue: 0,
  hiddenFromLeaderboard: isHidden,
  deleted: isDeleted,
);

LocalSession _session(
  DateTime start,
  int minutes, {
  String course = 'open',
  bool isDeleted = false,
}) => LocalSession(
  id: '$start $course',
  uid: 'me',
  courseId: course,
  startUtcMs: start.millisecondsSinceEpoch,
  endUtcMs: start.add(Duration(minutes: minutes)).millisecondsSinceEpoch,
  seconds: minutes * 60,
  createdAtMs: 0,
  updatedAtMs: 0,
  deleted: isDeleted,
);

List<LocalCourse> _courses() => [
  _course('open'),
  _course('hidden', isHidden: true),
  _course('gone', isDeleted: true),
];

// a wednesday
final _now = DateTime(2026, 6, 17, 14);

List<int> _minutes(List<LocalSession> sessions, {DateTime? now}) => [
  for (final period in StatisticsPeriod.values)
    sharedStudySeconds(sessions, _courses(), period, now ?? _now) ~/ 60,
];

void main() {
  test('each period counts its own days, a week from monday', () {
    expect(
      _minutes([
        _session(DateTime(2026, 6, 17, 9), 1),
        _session(DateTime(2026, 6, 15), 10),
        _session(DateTime(2026, 6, 14, 23), 100),
        _session(DateTime(2026, 5, 31, 23), 1000),
      ]),
      [1, 11, 111],
    );
  });

  test('hidden and deleted courses and deleted sessions are left out', () {
    final at = DateTime(2026, 6, 17, 9);
    expect(
      _minutes([
        _session(at, 5),
        _session(at, 10, course: 'hidden'),
        _session(at, 20, course: 'gone'),
        _session(at, 40, course: 'unknown'),
        _session(at.add(const Duration(hours: 1)), 80, isDeleted: true),
      ]),
      [5, 5, 5],
    );
  });

  test('a session over midnight counts whole on the day it started', () {
    final sessions = [_session(DateTime(2026, 6, 16, 23, 30), 60)];
    expect(_minutes(sessions), [0, 60, 60]);
    expect(_minutes(sessions, now: DateTime(2026, 6, 16, 23, 59)), [
      60,
      60,
      60,
    ]);
  });

  test('tomorrow waits, and a day holds no more than a day', () {
    expect(
      _minutes([
        _session(DateTime(2026, 6, 18), 30),
        _session(DateTime(2026, 6, 17), 20 * 60),
        _session(DateTime(2026, 6, 17, 1), 20 * 60),
      ]),
      [24 * 60, 24 * 60, 24 * 60],
    );
  });

  group('on the board', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    useSessionStorage();
    late String uid;

    setUp(() async {
      final database = LocalDatabase.instance;
      uid = database.currentUid!;
      final today = DateTime.now();
      final at = DateTime(today.year, today.month, today.day);
      for (final course in _courses()) {
        await database.putCourse(course);
      }
      await database.putSession(_session(at, 7));
      await database.putSession(_session(at, 30, course: 'hidden'));
      await database.putSession(_session(at, 30, course: 'gone'));
    });

    test('only the account that is stored here is counted', () {
      final now = DateTime.now();
      expect(ownStudySeconds(uid, StatisticsPeriod.today, now), 7 * 60);
      expect(ownStudySeconds('other', StatisticsPeriod.today, now), 0);
    });

    testWidgets('you rank by your own time in every period', (tester) async {
      final groups = FakeGroups();
      rankAll(groups, [student('a', 10), student('b', 5)]);
      await pumpGroups(tester, groups, uid: uid);

      for (final period in ['Today', 'Week', 'Month']) {
        await tester.tap(find.text(period));
        await settle(tester);
        expect(find.text('7 min'), findsOneWidget, reason: period);
        expect(find.text('30 min'), findsNothing);
        // second place, left of the first
        expect(
          tester.getCenter(find.text('You')).dx,
          lessThan(tester.getCenter(find.text('a')).dx),
        );
      }
    });

    testWidgets('the server value wins, a zero too', (tester) async {
      final groups = FakeGroups();
      rankAll(groups, [student('a', 10)]);
      await pumpGroups(tester, groups, uid: uid);
      expect(find.text('7 min'), findsOneWidget);

      for (final minutes in [3, 0]) {
        rankAll(groups, [student('a', 10), student(uid, minutes)]);
        await settle(tester);
        expect(find.text('$minutes min'), findsOneWidget);
        expect(find.text('7 min'), findsNothing);
        expect(find.text('You'), findsOneWidget);
      }
    });
  });
}
