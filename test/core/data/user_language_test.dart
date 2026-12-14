import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/user_language.dart';
import 'package:numer_app/core/data/sync/user_sync.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('user_language');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => directory.path,
        );
  });

  setUp(() => Storage.configureForUser('me'));

  tearDownAll(() async {
    await Storage.closeForSignOut();
    await directory.delete(recursive: true);
  });

  test(
    'a new language waits for the next sync and survives a restart',
    () async {
      expect(await saveUserLanguage('me', 'kk'), isTrue);
      await Storage.closeForSignOut();
      await Storage.configureForUser('me');

      final doc = LocalDatabase.instance.userDocOrNull!;
      expect(doc.dirty, isTrue);
      final sent = changedUserFields(userToRemote(doc), {'language': '"ru"'});
      expect(sent['language'], 'kk');
    },
  );

  test('the same language or another account writes nothing', () async {
    await saveUserLanguage('me', 'kk');
    final doc = LocalDatabase.instance.userDocOrNull!..dirty = false;
    expect(await saveUserLanguage('me', 'kk'), isFalse);
    expect(await saveUserLanguage('other', 'ru'), isFalse);
    expect(doc.dirty, isFalse);
    expect(doc.language, 'kk');
  });

  test('a phone that does not know it yet never clears it', () async {
    await Storage.configureForUser('fresh');
    final doc = LocalDatabase.instance.ensureUserDoc();
    final sent = changedUserFields(userToRemote(doc), {'language': '"ru"'});
    expect(sent.containsKey('language'), isFalse);

    applyRemoteUserFields(doc, {'language': 'ru'}, updatedAtMs: 1);
    expect(doc.language, isNull);
  });
}
