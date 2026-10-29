import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

// stands for a line of text in a drawing of a screen
class DrawnLine extends StatelessWidget {
  const DrawnLine({super.key, required this.width, this.isFaint = false});

  final double width;
  final bool isFaint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isFaint
            ? scheme.surfaceContainerHigh
            : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(NumerRadius.full),
      ),
      child: SizedBox(width: width, height: 8),
    );
  }
}
