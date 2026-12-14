import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSyncService implements SyncService {
  final calls = <String>[];

  @override
  Future<void> Function()? onBeforeStop;

  @override
  void addAfterPullListener(Future<void> Function() listener) {}

  @override
  Future<void> pushNow() async => calls.add('pushNow');

  @override
  Future<void> pushDirty() async => calls.add('pushDirty');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    directory = await Directory.systemTemp.createTemp('app_state_delete');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => directory.path,
        );
    await Storage.configureForUser('deleting');
  });

  tearDownAll(() async {
    await Storage.closeForSignOut();
    await directory.delete(recursive: true);
  });

  test('a deleted session goes out through the sync lock', () async {
    final sync = _FakeSyncService();
    final state = AppState(loadOverride: ({required force}) async {})
      ..bindSyncService(sync);
    final start = DateTime(2026, 1, 1, 9);

    await state.deleteSession(
      id: 's1',
      courseId: 'c1',
      startLocal: start,
      endLocal: start.add(const Duration(hours: 1)),
    );

    expect(sync.calls, ['pushNow']);
  });
}
