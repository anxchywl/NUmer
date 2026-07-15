import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const _spring = NumerSpring.reflow;
// the spring needs longer than its perceived duration to come to rest
const _restFactor = 1.5;

// follows the height of its child with a spring, or at once with reduce motion on
class SpringSize extends StatelessWidget {
  const SpringSize({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return AnimatedSize(
      duration: Duration(
        milliseconds: (_spring.seconds * _restFactor * 1000).round(),
      ),
      curve: const _SpringCurve(),
      alignment: Alignment.topCenter,
      child: child,
    );
  }
}

class _SpringCurve extends Curve {
  const _SpringCurve();

  @override
  double transformInternal(double t) =>
      _spring.simulate(0, 1).x(t * _spring.seconds * _restFactor);
}
