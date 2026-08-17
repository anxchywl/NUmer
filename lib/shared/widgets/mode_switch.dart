import 'dart:math';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'choice_mark.dart';
import 'spring_value.dart';

const double _height = 48;

// the line follows the choice, which the owner may refuse to change
class ModeSwitch extends StatelessWidget {
  const ModeSwitch({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
    this.color,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  // of the line, the accent without one
  final Color? color;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: _fittingScale(context, constraints.maxWidth)),
      child: Builder(builder: _bar),
    ),
  );

  // the longest label sets one size for all of them
  TextScaler _fittingScale(BuildContext context, double width) {
    final scaler = MediaQuery.textScalerOf(context);
    final style = context.text.itemStrong;
    final room = width / labels.length - 2 * NumerSpace.sm;
    var scale = scaler.scale(style.fontSize!) / style.fontSize!;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: Directionality.of(context),
        maxLines: 1,
      )..layout();
      scale = min(scale, room / painter.width);
      painter.dispose();
    }
    return TextScaler.linear(scale);
  }

  Widget _bar(BuildContext context) => SizedBox(
    height: _height,
    child: Stack(
      children: [
        Row(
          children: [
            for (final (index, label) in labels.indexed)
              Expanded(child: _label(context, index, label)),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: NumerSpace.xs,
          child: IgnorePointer(child: _mark()),
        ),
      ],
    ),
  );

  Widget _mark() => SpringValue(
    value: selected / (labels.length - 1),
    spring: NumerSpring.pop,
    builder: (context, place) => Align(
      // the spring may pass the end, the line may not
      alignment: Alignment(place.clamp(0, 1) * 2 - 1, 0),
      child: FractionallySizedBox(
        widthFactor: 1 / labels.length,
        child: Center(heightFactor: 1, child: ChoiceMark(color: color)),
      ),
    ),
  );

  Widget _label(BuildContext context, int index, String label) {
    final scheme = Theme.of(context).colorScheme;
    final isSelected = index == selected;
    return NumerPressable(
      selected: isSelected,
      onTap: () => onSelect(index),
      child: Container(
        height: _height,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: NumerSpace.sm),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: AnimatedDefaultTextStyle(
            duration: NumerMotion.of(context, NumerMotion.fast),
            style: context.text.itemStrong.copyWith(
              color: !isSelected
                  ? scheme.onSurfaceVariant
                  : color == null
                  ? scheme.primary
                  : scheme.onSurface,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
