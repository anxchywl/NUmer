import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';

class _FakeSyncService implements SyncService {
  final pushed = Completer<void>();

  @override
  Future<void> Function()? onBeforeStop;

  @override
  void addAfterPullListener(Future<void> Function() listener) {}

  @override
  Future<void> pushNow() => pushed.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'stopping sync waits for the sessions it just saved to go out',
    () async {
      final sync = _FakeSyncService();
      AppState(loadOverride: ({required force}) async {}).bindSyncService(sync);
      var saved = false;

      final beforeStop = sync.onBeforeStop!().then((_) => saved = true);
      await pumpEventQueue();
      expect(saved, isFalse);

      sync.pushed.complete();
      await beforeStop;
      expect(saved, isTrue);
    },
  );
}
