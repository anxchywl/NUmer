import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

// where one stands among a few steps
class StepDots extends StatelessWidget {
  const StepDots({
    super.key,
    required this.step,
    required this.count,
    required this.color,
  });

  final int step;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 6,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: NumerMotion.of(context, NumerMotion.slow),
            curve: NumerMotion.enter,
            width: i == step ? 18 : 6,
            height: 6,
            decoration: ShapeDecoration(
              color: color.withValues(alpha: i == step ? 1 : 0.35),
              shape: const StadiumBorder(),
            ),
          ),
      ],
    ),
  );
}
