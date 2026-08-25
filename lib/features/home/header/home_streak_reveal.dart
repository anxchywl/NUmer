import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

const _time = Duration(milliseconds: 500);

// the streak has a place in the header only while there is one
class HomeStreakReveal {
  HomeStreakReveal(TickerProvider vsync)
    : _clock = AnimationController(vsync: vsync, duration: _time);

  final AnimationController _clock;
  bool? _isWanted;
  bool _isReduced = false;
  int _count = 0;

  Listenable get changes => _clock;
  double get shown => NumerMotion.enter.transform(_clock.value);

  // a streak that ended leaves with its last number
  int get count => _count;

  void follow(int count, {required bool isSeen, required bool reduced}) {
    if (count > 0) _count = count;
    _isReduced = reduced;
    final isFirst = _isWanted == null;
    _isWanted = count > 0;
    if (isFirst) _clock.value = count > 0 ? 1 : 0;
    if (isSeen) settle();
  }

  // waits until home is in front, so the change is not missed
  void settle() {
    final isWanted = _isWanted;
    if (isWanted == null) return;
    final end = isWanted ? 1.0 : 0.0;
    if (_isReduced) {
      if (_clock.value != end) _clock.value = end;
      return;
    }
    final target = isWanted
        ? const {AnimationStatus.forward, AnimationStatus.completed}
        : const {AnimationStatus.reverse, AnimationStatus.dismissed};
    if (target.contains(_clock.status)) return;
    isWanted ? _clock.forward() : _clock.reverse();
  }

  void dispose() => _clock.dispose();
}
