import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

// takes its room when something comes and gives it back when it goes
class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: NumerMotion.of(context, NumerMotion.slow),
    switchInCurve: NumerMotion.enter,
    switchOutCurve: NumerMotion.exit,
    layoutBuilder: (current, previous) => Stack(
      alignment: Alignment.topCenter,
      fit: StackFit.passthrough,
      children: [
        for (final old in previous)
          IgnorePointer(
            key: old.key,
            child: ExcludeSemantics(child: old),
          ),
        ?current,
      ],
    ),
    transitionBuilder: (child, animation) => SizeTransition(
      sizeFactor: animation,
      axisAlignment: -1,
      child: FadeTransition(opacity: animation, child: child),
    ),
    child: KeyedSubtree(
      key: ValueKey(child == null),
      child: child ?? const SizedBox.shrink(),
    ),
  );
}
