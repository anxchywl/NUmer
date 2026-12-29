import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/features/auth/data/local_user_data.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _boxes = [
  'user',
  'courses',
  'sessions',
  'goals',
  'sync',
  'conflicts',
  'meta',
  'habits',
  'habit_history',
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;
  var userCount = 0;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async => call.method == 'initialize' ? true : null,
        );
    directory = await Directory.systemTemp.createTemp('local_user_data');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => directory.path,
        );
  });

  tearDownAll(() async {
    await Storage.closeForSignOut();
    await directory.delete(recursive: true);
  });

  Future<String> signedIn() async {
    final uid = 'local${userCount++}';
    await Storage.configureForUser(uid);
    return uid;
  }

  Future<List<bool>> boxesOf(String uid) =>
      Future.wait([for (final box in _boxes) Hive.boxExists('${uid}_$box')]);

  test('the sessions of others that 1.0.3 kept are dropped', () async {
    final uid = await signedIn();
    await Storage.closeForSignOut();
    final names = ['${uid}_peer_sessions', '${uid}_peer_courses'];
    for (final name in names) {
      await (await Hive.openBox<Object>(name)).close();
    }

    await Storage.configureForUser(uid);

    expect(await Future.wait(names.map(Hive.boxExists)), [false, false]);
  });

  test('erasing deletes every box of the user and keeps other users', () async {
    final other = await signedIn();
    await Storage.closeForSignOut();
    final uid = await signedIn();

    await closeLocalUserData(uid, erase: true);

    expect(await boxesOf(uid), everyElement(isFalse));
    expect(await boxesOf(other), everyElement(isTrue));
  });

  test('keeping closes the boxes and leaves them on disk', () async {
    final uid = await signedIn();

    await closeLocalUserData(uid, erase: false);

    expect(await boxesOf(uid), everyElement(isTrue));
    expect(LocalDatabase.instance.currentUid, isNull);
  });

  test('clears the per-user preferences and keeps the rest', () async {
    final uid = await signedIn();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setInt('user_${uid}_lastTab', 2);
    await prefs.setString('fcm_saved_token_$uid', 'token');
    await prefs.setInt('fcm_saved_at_$uid', 1);
    await prefs.setString('email_index_written_$uid', 'a@x.test');
    await prefs.setString('timer_planned_1', 'x');
    await prefs.setString('themeMode', 'dark');
    await prefs.setString('muto_v1_${uid}_draft', '{}');
    await prefs.setString('muto_v1_${uid}_search_history', '[]');
    await prefs.setStringList('muto_v1_${uid}_contacts', ['telegram']);
    await prefs.setStringList('events_telegram_v1_$uid', ['@student']);
    await prefs.setStringList('events_telegram_v1_someone', ['@someone']);
    await prefs.setBool('muto_rules_accepted_v1_$uid', true);
    await prefs.setBool('notifications_campus_v1_$uid', false);
    await prefs.setBool('clavis_opening_v1_$uid', true);
    await prefs.setString('campus_language_v1_$uid', 'ru');
    await prefs.setBool('notifications_campus_v1_someone', false);
    await prefs.setInt('user_someone_lastTab', 1);
    await prefs.setString('muto_v1_someone_draft', '{}');

    await closeLocalUserData(uid, erase: true);

    expect(prefs.getKeys(), {
      'user_someone_lastTab',
      'muto_v1_someone_draft',
      'events_telegram_v1_someone',
      'notifications_campus_v1_someone',
    });
  });

  test(
    'a deleted account takes its choices with it, a sign-out does not',
    () async {
      final uid = await signedIn();
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      final layout = HomeLayoutStore(prefs);
      for (final account in [uid, 'someone']) {
        layout.add(account, HomeWidgetKind.gpa, HomeWidgetSize.small);
        await layout.finishTour(account);
        await prefs.setStringList('home_news_read_v1_$account', ['a']);
      }
      // chosen in an older version
      await prefs.setDouble('gpa_target_v1_$uid', 3.5);
      await prefs.setString('gpa_semester_v1_$uid', 's1');
      await prefs.setDouble('gpa_target_v1_someone', 3.5);
      await prefs.setString('gpa_semester_v1_someone', 's1');
      Iterable<String> keysOf(String account) =>
          prefs.getKeys().where((key) => key.endsWith(account));

      await closeLocalUserData(uid, erase: true);
      expect(keysOf(uid), hasLength(5));

      await eraseDeletedAccount(uid);
      expect(keysOf(uid), isEmpty);
      expect(keysOf('someone'), hasLength(5));
    },
  );

  test('reports unsynced changes until they are pushed', () async {
    await signedIn();
    expect(hasUnsyncedChanges(LocalDatabase.instance), isFalse);

    await Storage.saveCourses([
      Course(
        id: 'c1',
        name: 'name',
        day: 'monday',
        start: '09:00',
        end: '10:00',
        colorValue: 0,
      ),
    ]);
    expect(hasUnsyncedChanges(LocalDatabase.instance), isTrue);

    for (final course in LocalDatabase.instance.coursesBox.values) {
      course.dirty = false;
      await course.save();
    }
    expect(hasUnsyncedChanges(LocalDatabase.instance), isFalse);
  });

  test('a late sign-out cleanup leaves the next account open', () async {
    final previous = await signedIn();
    await Storage.closeForSignOut();
    final next = await signedIn();
    var stopped = false;

    final closed = await closeSignedOutUser(
      previous,
      stopSync: () async => stopped = true,
    );

    expect(closed, isFalse);
    expect(stopped, isFalse);
    expect(LocalDatabase.instance.currentUid, next);
    expect(await boxesOf(previous), everyElement(isTrue));
  });

  test('a sign-out cleanup keeps what is still unsynced', () async {
    final uid = await signedIn();
    await Storage.saveCourses([
      Course(
        id: 'c1',
        name: 'name',
        day: 'monday',
        start: '09:00',
        end: '10:00',
        colorValue: 0,
      ),
    ]);

    expect(await closeSignedOutUser(uid), isTrue);

    expect(await boxesOf(uid), everyElement(isTrue));
    expect(LocalDatabase.instance.currentUid, isNull);
  });
}
