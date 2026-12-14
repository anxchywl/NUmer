import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/storage.dart';

void useSessionStorage() {
  late Directory directory;
  var userCount = 0;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('time_zones');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => directory.path,
        );
  });

  setUp(() => Storage.configureForUser('zone${userCount++}'));

  tearDownAll(() async {
    await Storage.closeForSignOut();
    await directory.delete(recursive: true);
  });
}

Future<void> study(DateTime startLocal, {int minutes = 30}) =>
    Storage.addSession(
      courseId: 'math',
      startLocal: startLocal,
      endLocal: startLocal.add(Duration(minutes: minutes)),
      kind: 'manual',
    );
