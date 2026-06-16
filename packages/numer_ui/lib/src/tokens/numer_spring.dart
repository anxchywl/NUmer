import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

// a spring named by perceived duration and bounce, the way ios describes them
class NumerSpring {
  const NumerSpring(this.seconds, {this.bounce = 0});

  static const NumerSpring follow = NumerSpring(0.15);
  static const NumerSpring press = NumerSpring(0.2);
  static const NumerSpring exit = NumerSpring(0.25);
  static const NumerSpring pop = NumerSpring(0.35, bounce: 0.2);
  static const NumerSpring release = NumerSpring(0.35, bounce: 0.15);
  static const NumerSpring settle = NumerSpring(0.4, bounce: 0.15);
  static const NumerSpring reflow = NumerSpring(0.4);
  static const NumerSpring dismiss = NumerSpring(0.4, bounce: 0.2);
  static const NumerSpring glide = NumerSpring(0.42);
  static const NumerSpring sheet = NumerSpring(0.5);

  final double seconds;
  final double bounce;

  SpringDescription get description => SpringDescription.withDurationAndBounce(
    duration: Duration(microseconds: (seconds * 1e6).round()),
    bounce: bounce,
  );

  SpringSimulation simulate(double from, double to, {double velocity = 0}) =>
      SpringSimulation(description, from, to, velocity, snapToEnd: true);
}

extension NumerSpringController on AnimationController {
  // needs an unbounded controller, a bouncing spring passes its target
  TickerFuture springTo(
    double target,
    NumerSpring spring, {
    double velocity = 0,
  }) => animateWith(spring.simulate(value, target, velocity: velocity));
}
