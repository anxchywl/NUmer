import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'spring_in.dart';

const _height = 8.0;

// a share of one in the accent, or in the colour of what it measures
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    this.color,
    this.hasTrack = true,
  });

  final double value;
  final Color? color;
  final bool hasTrack;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(NumerRadius.sm / 2);
    return SizedBox(
      height: _height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: hasTrack ? colors.secondaryContainer : null,
          borderRadius: radius,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => SpringIn(
            value: value.clamp(0, 1).toDouble(),
            builder: (context, shown) => Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(
                // a little study is still seen
                width: value <= 0
                    ? 0
                    : (shown * constraints.maxWidth).clamp(
                        _height,
                        math.max(_height, constraints.maxWidth),
                      ),
                height: _height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color ?? colors.primary,
                    borderRadius: radius,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
