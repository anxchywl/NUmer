import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const _arrival = Duration(milliseconds: 800);

// the own page darkens first, the sample one takes over in the dark
class TourArrival extends StatelessWidget {
  const TourArrival.dark({
    super.key,
    required this.isShown,
    required this.child,
  }) : _curve = const Interval(0, 0.6, curve: Curves.easeInOut);

  const TourArrival.sample({
    super.key,
    required this.isShown,
    required this.child,
  }) : _curve = const Interval(0.4, 1, curve: Curves.easeInOut);

  final bool isShown;
  final Widget child;
  final Curve _curve;

  static Duration of(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? NumerMotion.slow : _arrival;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: isShown ? 1 : 0,
    duration: isShown ? of(context) : NumerMotion.slow,
    curve: isShown ? _curve : Curves.easeInOut,
    child: child,
  );
}
