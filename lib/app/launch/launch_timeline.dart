import 'dart:math';

// points on the picture's own clock, in seconds of the first run
abstract final class SkyTime {
  static const galaxy = 0.75;
  static const hold = 1.5;
  static const constellation = 3.4;
  static const drawn = 5.3;
  static const skip = 6.3;
  static const homeQuick = 6.6;
  static const homeFirstRun = 6.75;
  static const end = 8.2;
}

const launchGrace = 0.15;

// how many times faster than the first run each stretch goes on a normal launch
const _pace = [
  (1.6, 3.8),
  (3.3, 5.0),
  (4.2, 6.5),
  (5.2, 3.6),
  (5.5, 2.0),
  (6.8, 4.0),
  (double.infinity, 3.4),
];

// a late frame slows the picture instead of making it jump
const _longestStep = 0.05;

class LaunchTimeline {
  LaunchTimeline({required this.firstRun}) : t = firstRun ? 0 : -1;

  final bool firstRun;
  double t;
  double turned = 0;
  double _elapsed = 0;
  double? _speed;
  bool _skipAsked = false;

  double get home => firstRun ? SkyTime.homeFirstRun : SkyTime.homeQuick;
  bool get started => t >= 0;
  bool get revealsHome => t >= home;
  bool get ended => t >= SkyTime.end;

  void skip() => _skipAsked = firstRun && t > 0.2;

  void tick(double seconds, {required bool ready}) {
    final dt = min(_longestStep, seconds);
    // real time, a slow frame must not stretch the grace
    _elapsed += seconds;
    if (firstRun) {
      _tickFirstRun(dt, ready);
    } else {
      _tickLaunch(dt, ready);
    }
  }

  void _tickFirstRun(double dt, bool ready) {
    t += dt;
    if (!ready) t = min(t, SkyTime.drawn);
    if (_skipAsked && ready) t = max(t, SkyTime.skip);
  }

  void _tickLaunch(double dt, bool ready) {
    if (t < 0) {
      if (ready) {
        t = SkyTime.constellation;
      } else if (_elapsed > launchGrace) {
        t = SkyTime.galaxy;
      }
      return;
    }
    final pace = _pace.firstWhere((stretch) => t < stretch.$1).$2;
    final goal = ready ? pace : _slowing(pace);
    final speed = _speed;
    var next = speed == null ? goal : speed + (goal - speed) * min(1, dt * 14);
    if (!ready) next = min(next, goal);
    _speed = next;
    t += next * dt;
    turned += dt * 2;
  }

  // slower towards the hold, so the galaxy never stops with a jolt
  double _slowing(double pace) {
    if (t >= SkyTime.hold) return 0;
    return max(0.02, min(pace, (SkyTime.hold - t) * 6));
  }
}
