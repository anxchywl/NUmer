import 'package:connectivity_plus/connectivity_plus.dart';

class SyncSchedule {
  const SyncSchedule({this.minPullInterval = const Duration(minutes: 10)});

  final Duration minPullInterval;

  bool shouldPull({
    required int nowMs,
    required int? lastPullMs,
    required bool force,
  }) {
    if (force || lastPullMs == null) return true;
    return nowMs < lastPullMs ||
        nowMs - lastPullMs >= minPullInterval.inMilliseconds;
  }
}

bool isOnline(List<ConnectivityResult> results) =>
    results.any((result) => result != ConnectivityResult.none);
