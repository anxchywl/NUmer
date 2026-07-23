import 'package:flutter/material.dart';

import 'package:numer_app/shared/widgets/spring_in.dart';

import '../parts/face_ring.dart';

class HabitRing extends StatelessWidget {
  const HabitRing({
    super.key,
    required this.size,
    required this.stroke,
    required this.progress,
    this.hasEnd = true,
    this.child,
  });

  final double size;
  final double stroke;
  final double progress;

  // the dot, and the check in its place on a full ring
  final bool hasEnd;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return SpringIn(
      value: progress,
      builder: (context, value) {
        final shown = value.clamp(0.0, 1.0);
        return FaceRing(
          size: size,
          stroke: stroke,
          track: primary.withValues(alpha: 0.15),
          arcs: [if (shown > 0.001) RingArc(0, shown, primary)],
          end: hasEnd && shown > 0.001 ? shown : null,
          isDone: progress >= 1,
          child: child,
        );
      },
    );
  }
}
