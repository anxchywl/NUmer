import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/user_sync.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;
  var userCount = 0;
  final db = LocalDatabase.instance;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('local_database');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => directory.path,
        );
  });

  setUp(() => Storage.configureForUser('user${userCount++}'));

  tearDownAll(() async {
    await Storage.closeForSignOut();
    await directory.delete(recursive: true);
  });

  test('a user doc created on the device does not push over the server', () {
    final doc = db.ensureUserDoc();

    expect(doc.dirty, isFalse);
    expect(doc.updatedAtMs, 0);
  });

  test('an account opened again while it closes ends up open', () async {
    final uid = db.currentUid!;
    final closing = Storage.closeForSignOut();
    expect(db.currentUid, isNull);
    await Storage.configureForUser(uid);
    await closing;
    expect(db.currentUid, uid);
    expect(db.coursesBox.isOpen, isTrue);
  });

  test('clearing removes habits and their history', () async {
    final uid = db.currentUid!;
    await db.putHabitHistory(
      LocalHabitHistory(
        id: 'h1_day',
        uid: uid,
        habitId: 'h1',
        dateKey: 'day',
        completedAtMs: 1,
        updatedAtMs: 1,
      ),
    );

    await db.clearAll();

    expect(db.dirtyHabitHistory(), isEmpty);
  });

  test(
    'deleting a session this device never stored leaves a tombstone',
    () async {
      final start = DateTime.utc(2026, 1, 1, 9);

      await Storage.deleteSession(
        'remote-only',
        courseId: 'c1',
        startUtc: start,
        endUtc: start.add(const Duration(hours: 1)),
      );

      final tombstone = db.getSessionById('remote-only')!;
      expect(tombstone.deleted, isTrue);
      expect(tombstone.dirty, isTrue);
      expect(tombstone.seconds, 3600);
    },
  );

  test('a failed open leaves no account current', () async {
    // hive refuses box names over 255 characters
    final uid = 'x' * 300;

    await expectLater(db.openForUser(uid), throwsA(anything));

    expect(db.currentUid, isNull);
  });

  test('a second account waits for the open in flight', () async {
    final first = db.openForUser('first-in-line');
    final second = db.openForUser('second-in-line');

    await Future.wait([first, second]);

    expect(db.currentUid, 'second-in-line');
    expect(Hive.isBoxOpen('first-in-line_user'), isFalse);
    expect(Hive.isBoxOpen('second-in-line_user'), isTrue);
  });

  test('only a newly chosen avatar replaces the old image', () async {
    await Storage.setProfileAvatarIndex(3);
    expect(db.getMeta(avatarReplacesImageMetaKey), isTrue);

    await db.clearMetaKey(avatarReplacesImageMetaKey);
    await Storage.setProfileAvatarIndex(3);
    expect(db.getMeta(avatarReplacesImageMetaKey), isNull);
  });

  test('choosing the same avatar still replaces an image', () async {
    final doc = db.ensureUserDoc()
      ..avatarIndex = 3
      ..avatarImage = Uint8List.fromList([1]);
    await doc.save();

    await Storage.setProfileAvatarIndex(3);

    expect(db.getMeta(avatarReplacesImageMetaKey), isTrue);
  });
}
