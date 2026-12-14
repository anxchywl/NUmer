import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    directory = await Directory.systemTemp.createTemp('app_state_reset');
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

  test('a reset at sign-out keeps unsynced records on the device', () async {
    await Storage.configureForUser('signing-out');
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
    final state = AppState(loadOverride: ({required force}) async {});

    state.reset();
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(LocalDatabase.instance.dirtyCourses(), hasLength(1));
    expect(state.isLoaded, isFalse);
  });
}
