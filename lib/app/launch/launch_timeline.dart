import 'dart:math';

// the galaxy is there, home may take over
const skyBorn = 1.7;

// how fast the picture's own clock runs
const _pace = 2.05;
const _firstRunPace = 0.7;

// home comes in over a galaxy that drifts closer
const _partingPace = 1.1;

// a late frame slows the picture instead of making it jump
const _longestStep = 0.05;

class LaunchTimeline {
  LaunchTimeline({required this.firstRun});

  final bool firstRun;
  double t = 0;
  double turned = 0;
  double _speed = 0;

  bool get isBorn => t >= skyBorn;

  void tick(double seconds, {required bool ready}) {
    final dt = min(_longestStep, seconds);
    final pace = firstRun ? _firstRunPace : _pace;
    _speed = ready ? pace : _slowing(pace);
    t = min(skyBorn, t + _speed * dt);
    turned += dt;
  }

  void part(double seconds) {
    final dt = min(_longestStep, seconds);
    _speed += (_partingPace - _speed) * min(1, dt * 14);
    t += _speed * dt;
    turned += dt;
  }

  // slower towards the end, so a galaxy that waits never stops with a jolt
  double _slowing(double pace) => max(0.02, min(pace, (skyBorn - t) * 6));
}
