import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

// every tile sways on its own beat, so the grid never moves as one
class JiggleSway {
  JiggleSway.random(Size size, [Random? random])
    : this._(size, random ?? Random());

  JiggleSway._(Size size, Random random)
    : _angle = _degrees(size) * pi / 180,
      _turn = (size.width > 200 ? 0.30 : 0.26) + _spread(random) * 2,
      _bob = 0.34 + _spread(random) * 2,
      _turnPhase = random.nextDouble() * 2 * pi,
      _bobPhase = random.nextDouble() * 2 * pi;

  final double _angle;
  final double _turn;
  final double _bob;
  final double _turnPhase;
  final double _bobPhase;

  // a wide tile turns less, its corners travel further
  static double _degrees(Size size) {
    if (size.height > 200) return 0.4;
    return size.width > 200 ? 0.5 : 0.8;
  }

  static double _spread(Random random) => (random.nextDouble() * 2 - 1) * 0.02;

  double angleAt(double seconds) =>
      _angle * sin(seconds * 2 * pi / _turn + _turnPhase);

  double bobAt(double seconds) => sin(seconds * 2 * pi / _bob + _bobPhase);
}

// one clock for the whole grid, it only ticks while something sways
class HomeJiggle extends ChangeNotifier {
  HomeJiggle(TickerProvider vsync)
    : _amount = AnimationController.unbounded(vsync: vsync, value: 0) {
    _ticker = vsync.createTicker(_tick);
  }

  final AnimationController _amount;
  late final Ticker _ticker;
  double seconds = 0;
  bool _isOn = false;

  double get amount => _amount.value.clamp(0.0, 1.0);
  bool get isTicking => _ticker.isActive;

  void _tick(Duration elapsed) {
    seconds = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    notifyListeners();
    if (!_isOn && !_amount.isAnimating) _ticker.stop();
  }

  void set({required bool on}) {
    if (on == _isOn) return;
    _isOn = on;
    _amount.springTo(on ? 1 : 0, NumerSpring.release);
    if (on && !_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _amount.dispose();
    super.dispose();
  }
}
