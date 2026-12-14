import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/entities/entities.dart';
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

LocalSession _session(
  DateTime start,
  Duration length, {
  String course = 'c',
  bool deleted = false,
}) => LocalSession(
  id: '$start$course',
  uid: 'aru',
  courseId: course,
  startUtcMs: start.millisecondsSinceEpoch,
  endUtcMs: start.add(length).millisecondsSinceEpoch,
  seconds: length.inSeconds,
  createdAtMs: 0,
  updatedAtMs: 0,
  dirty: false,
  deleted: deleted,
);

LocalCourse _course(String id, {bool isHidden = false}) => LocalCourse(
  id: id,
  uid: 'aru',
  updatedAtMs: 0,
  name: 'Course $id',
  day: '',
  start: '',
  end: '',
  colorValue: 1,
  hiddenFromLeaderboard: isHidden,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const hour = Duration(hours: 1);

  test('counts a session on the day it started, as the board does', () {
    final now = DateTime(2026, 11, 28, 12);
    final stats = memberSubjects(
      [
        // over midnight, it belongs to yesterday
        _session(DateTime(2026, 11, 27, 23, 30), hour),
        _session(DateTime(2026, 11, 28, 9), hour),
        _session(DateTime(2026, 11, 28, 10), hour, course: 'hidden'),
        _session(DateTime(2026, 11, 28, 10), hour, course: 'unknown'),
        _session(DateTime(2026, 11, 28, 8), hour, deleted: true),
      ],
      [_course('c'), _course('hidden', isHidden: true)],
      StatisticsPeriod.today,
      now,
    );

    expect(stats.totalSeconds, 3600);
    expect(stats.subjectStats.keys, ['c']);
    expect(stats.subjectStats['c']!.name, 'Course c');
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

    Future<List<Object>> open(String member) async {
      final heard = <Object>[];
      final subscription =
          GroupService(
                firestore: store,
                auth: _Auth(),
                profileSource: _Profiles(),
              )
              .watchMemberStats(
                groupId: 'g',
                targetUserId: member,
                period: StatisticsPeriod.today,
                forceRefresh: true,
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

    test('reads only what changed in the period', () async {
      final now = DateTime.now();
      final midnight = DateTime(now.year, now.month, now.day);
      Json session(DateTime at) => {
        'courseId': 'c',
        'startUtc': Timestamp.fromDate(at),
        'endUtc': Timestamp.fromDate(at),
        'seconds': 600,
        'updatedAt': Timestamp.fromDate(at),
      };
      store.docs['users/aru/courses/c'] = {
        'name': 'Physics',
        'updatedAt': Timestamp.fromDate(DateTime(2025)),
      };
      store.docs['users/aru/sessions/new'] = session(midnight);
      store.docs['users/aru/sessions/old'] = session(DateTime(2025));

      expect(await open('aru'), unorderedEquals([0, 600, 'done']));
      final sessions = store.opened.singleWhere(
        (query) => query.path == 'users/aru/sessions',
      );
      expect(
        (sessions.filters['updatedAt'] as DateTime).toLocal(),
        midnight.subtract(hour),
      );
      expect(await Storage.getPeerSessions('aru'), hasLength(1));
    });

    test('says when the server cannot be reached', () async {
      store.failure = FirebaseException(
        plugin: 'firestore',
        code: 'unavailable',
      );
      expect(await open('tim'), unorderedEquals([0, isA<FirebaseException>()]));
    });
  });
}
