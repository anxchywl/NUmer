import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/features/groups/data/member_study.dart';
import 'package:numer_app/features/groups/groups.dart';

import 'fake_store.dart';

class _User implements User {
  @override
  String get uid => 'me';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Auth implements FirebaseAuth {
  @override
  User? get currentUser => _User();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Profiles implements PublicProfileSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Json _breakdown(Map<String, int> days) => {
  'courses': [
    {'id': 'c', 'name': 'Physics', 'colorValue': 1},
  ],
  'courseDaily': [
    for (final MapEntry(:key, :value) in days.entries)
      {'date': key, 'courseId': 'c', 'seconds': value},
  ],
};

String _key(DateTime day) => day.toIso8601String().substring(0, 10);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('adds up the days of the period', () {
    final now = DateTime(2026, 11, 26, 12);
    final breakdown = _breakdown({
      '2026-10-31': 1,
      '2026-11-02': 20,
      '2026-11-23': 300,
      '2026-11-26': 4000,
    });
    int total(StatisticsPeriod period) =>
        memberSubjects(breakdown, period, now).totalSeconds;

    expect(total(StatisticsPeriod.today), 4000);
    expect(total(StatisticsPeriod.last7Days), 4300);
    expect(total(StatisticsPeriod.lastMonth), 4320);
    final subject = memberSubjects(
      breakdown,
      StatisticsPeriod.today,
      now,
    ).subjectStats['c']!;
    expect((subject.name, subject.colorValue), ('Physics', 1));
  });

  test('a member without totals has no courses', () {
    final stats = memberSubjects(
      const {},
      StatisticsPeriod.today,
      DateTime(2026),
    );
    expect(stats.totalSeconds, 0);
    expect(stats.subjectStats, isEmpty);
  });

  group('the pop-up', () {
    late Directory directory;
    late FakeStore store;

    setUpAll(() async {
      directory = await Directory.systemTemp.createTemp('member_study');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => directory.path,
          );
      await Storage.configureForUser('me');
    });

    setUp(() => store = FakeStore());

    tearDownAll(() async {
      await Storage.closeForSignOut();
      await directory.delete(recursive: true);
    });

    late GroupService groups;

    Future<List<Object>> open(String member, {bool isFresh = true}) async {
      if (isFresh) {
        groups = GroupService(
          firestore: store,
          auth: _Auth(),
          profileSource: _Profiles(),
        );
      }
      final heard = <Object>[];
      final subscription = groups
          .watchMemberStats(
            groupId: 'g',
            targetUserId: member,
            period: StatisticsPeriod.today,
            forceRefresh: isFresh,
            onDeltaApplied: () => heard.add('done'),
          )
          .listen(
            (stats) => heard.add(stats.totalSeconds),
            onError: (Object error) => heard.add(error),
          );
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await subscription.cancel();
      return heard;
    }

    test('reads the totals of the server and never a session', () async {
      final now = DateTime.now();
      store.docs['users/aru/aggregates/courseBreakdown'] = _breakdown({
        _key(now): 600,
        '2025-01-01': 50,
      });

      expect(await open('aru'), unorderedEquals([600, 'done']));
      expect(store.opened, isEmpty);
      // what was seen today stands there at once
      expect(await open('aru', isFresh: false), [600]);
    });

    test('says when the server cannot be reached', () async {
      store.failure = FirebaseException(
        plugin: 'firestore',
        code: 'unavailable',
      );
      expect(await open('tim'), [isA<FirebaseException>()]);
    });
  });
}
