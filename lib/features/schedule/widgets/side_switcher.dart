import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const _shift = 0.12;

// a day or a week comes in from the side it lies on
class SideSwitcher extends StatelessWidget {
  const SideSwitcher({
    super.key,
    required this.shown,
    required this.isForward,
    required this.child,
  });

  final Object shown;
  final bool isForward;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: NumerMotion.of(context, NumerMotion.slow),
    reverseDuration: NumerMotion.of(context, NumerMotion.fast),
    switchInCurve: NumerMotion.enter,
    switchOutCurve: NumerMotion.exit,
    layoutBuilder: (current, previous) => Stack(
      alignment: Alignment.topCenter,
      children: [
        for (final old in previous)
          Positioned.fill(
            key: old.key,
            child: OverflowBox(
              alignment: Alignment.topCenter,
              minHeight: 0,
              maxHeight: double.infinity,
              child: IgnorePointer(child: ExcludeSemantics(child: old)),
            ),
          ),
        ?current,
      ],
    ),
    transitionBuilder: (child, animation) {
      final isComing = child.key == ValueKey(shown);
      final side = isForward == isComing ? _shift : -_shift;
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: Offset(side, 0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      );
    },
    child: KeyedSubtree(key: ValueKey(shown), child: child),
  );
}

// a flick to the side, one step whatever its length
class SideSwipe extends StatelessWidget {
  const SideSwipe({super.key, required this.onTurn, required this.child});

  // null while there is nothing to turn to
  final ValueChanged<int>? onTurn;
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onHorizontalDragEnd: (details) {
      final speed = details.primaryVelocity ?? 0;
      if (speed.abs() > 100) onTurn?.call(speed < 0 ? 1 : -1);
    },
    child: child,
  );
}
