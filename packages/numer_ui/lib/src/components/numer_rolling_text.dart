import 'package:flutter/material.dart';

import '../tokens/numer_motion.dart';

const _rise = Offset(0, 0.4);

// a value at the end of its row, the next one rolls in over it
class NumerRollingText extends StatelessWidget {
  const NumerRollingText(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: NumerMotion.of(context, NumerMotion.slow),
    switchInCurve: NumerMotion.enter,
    switchOutCurve: NumerMotion.exit,
    layoutBuilder: (current, previous) => Stack(
      alignment: AlignmentDirectional.centerEnd,
      children: [
        for (final child in previous)
          Positioned.fill(
            key: child.key,
            child: ExcludeSemantics(child: child),
          ),
        ?current,
      ],
    ),
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(begin: _rise, end: Offset.zero).animate(animation),
        child: child,
      ),
    ),
    child: Text(
      text,
      key: ValueKey(text),
      textAlign: TextAlign.end,
      style: style,
    ),
  );
}
