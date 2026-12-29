import 'dart:math';

const homeAt = 0.85;
const _firstHomeAt = 2.4;
const _breathPeriod = 3.0;

// the rise never plays faster or slower than this, in seconds
const shortestRise = 0.7;
const longestRise = 2.4;

// the water holds back a little, a page that is ready hurries it anyway
const _reserve = 1.3;

// how quickly the pace follows a page that is ready early
const _paceTime = 0.12;

// a late frame slows the picture instead of making it jump
const _longestStep = 0.05;

class LaunchTimeline {
  LaunchTimeline({required this.firstRun, double expectedWait = homeAt})
    : _pace =
          homeAt /
          (firstRun
              ? _firstHomeAt
              : (expectedWait * _reserve).clamp(shortestRise, longestRise));

  final bool firstRun;
  double t = 0;
  double _pace;
  double _waiting = 0;

  bool get settled => t >= homeAt;
  double get breath => (1 - cos(2 * pi * _waiting / _breathPeriod)) * 0.5;

  void tick(double seconds, {bool isReady = false}) {
    final dt = min(_longestStep, seconds);
    if (settled) {
      _waiting += dt;
      return;
    }
    if (isReady && !firstRun) {
      const fastest = homeAt / shortestRise;
      _pace += (fastest - _pace) * (1 - exp(-dt / _paceTime));
    }
    t = min(homeAt, t + dt * _pace);
  }
}
