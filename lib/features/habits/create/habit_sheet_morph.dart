import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

// one sheet that turns into another in place, the height follows
class HabitSheetMorph extends StatelessWidget {
  const HabitSheetMorph({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _morph(context, box.maxHeight));

  Widget _morph(BuildContext context, double maxHeight) {
    final content = AnimatedSwitcher(
      duration: NumerMotion.of(context, NumerMotion.slow),
      switchInCurve: NumerMotion.enter,
      switchOutCurve: NumerMotion.enter.flipped,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          for (final child in previous)
            Positioned.fill(
              key: child.key,
              // the old one keeps its height instead of being squeezed
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: 0,
                maxHeight: maxHeight,
                child: IgnorePointer(child: child),
              ),
            ),
          ?current,
        ],
      ),
      child: child,
    );
    if (MediaQuery.disableAnimationsOf(context)) return content;
    return AnimatedSize(
      duration: NumerMotion.slow,
      curve: NumerMotion.enter,
      alignment: Alignment.topCenter,
      child: content,
    );
  }
}
