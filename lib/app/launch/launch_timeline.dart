import 'dart:math';

const homeAt = 0.85;
const _firstHomeAt = 2.4;
const _breathPeriod = 3.0;

// a late frame slows the picture instead of making it jump
const _longestStep = 0.05;

class LaunchTimeline {
  LaunchTimeline({required this.firstRun});

  final bool firstRun;
  double t = 0;
  double _waiting = 0;

  bool get settled => t >= homeAt;
  double get breath => (1 - cos(2 * pi * _waiting / _breathPeriod)) * 0.5;

  void tick(double seconds) {
    final dt = min(_longestStep, seconds);
    if (settled) {
      _waiting += dt;
      return;
    }
    t = min(homeAt, t + dt * (firstRun ? homeAt / _firstHomeAt : 1));
  }
}
