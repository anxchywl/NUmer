import 'package:flutter/material.dart';

import '../tokens/numer_motion.dart';
import '../tokens/numer_space.dart';
import '../tokens/numer_spring.dart';
import '../tokens/numer_text.dart';
import '../tokens/numer_tile_text.dart';
import 'numer_choice_mark.dart';
import 'numer_pressable.dart';
import 'numer_spring_value.dart';

const _target = 48.0;

// one answer of several, a chosen one has a line under it
class NumerWordChoice extends StatelessWidget {
  const NumerWordChoice({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.leading,
    this.color,
    this.resting = 0,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final Widget? leading;

  // of the line, the accent without one
  final Color? color;

  // how much of the line shows before it is chosen
  final double resting;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = onTap == null
        ? scheme.onSurface.withValues(alpha: 0.38)
        : isSelected
        ? (color == null ? scheme.primary : scheme.onSurface)
        : scheme.onSurfaceVariant;
    final leading = this.leading;
    return NumerPressable(
      selected: isSelected,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: NumerSpace.sm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: NumerSpace.sm,
          children: [
            ?leading,
            // the line is centred under the words, not under the icon
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _target),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: NumerSpace.md,
                      ),
                      child: AnimatedDefaultTextStyle(
                        duration: NumerMotion.of(context, NumerMotion.fast),
                        style: context.text.itemStrong.copyWith(color: ink),
                        child: Text(label),
                      ),
                    ),
                    Positioned(bottom: NumerSpace.xs, child: _mark()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mark() => NumerSpringValue(
    value: isSelected ? 1 : resting,
    spring: NumerSpring.pop,
    builder: (context, shown) => Transform.scale(
      scaleX: shown.clamp(0, 1.2),
      child: NumerChoiceMark(color: color),
    ),
  );
}
