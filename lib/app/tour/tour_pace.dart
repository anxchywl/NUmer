import 'dart:async';

// the pauses between the steps, all of them end when the tour leaves
class TourPace {
  final _running = <Timer, Completer<void>>{};
  bool isShort = false;

  Future<void> wait(int milliseconds) {
    final completer = Completer<void>();
    final duration = Duration(
      milliseconds: isShort ? (milliseconds * 0.4).round() : milliseconds,
    );
    final timer = Timer(duration, () {
      _running.removeWhere((_, value) => value == completer);
      completer.complete();
    });
    _running[timer] = completer;
    return completer.future;
  }

  void dispose() {
    for (final entry in _running.entries) {
      entry.key.cancel();
      entry.value.complete();
    }
    _running.clear();
  }
}
