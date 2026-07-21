import 'dart:math';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'spring_value.dart';

const double _height = 44;

// touched a little higher than it is drawn
const double _target = 48;

// the thumb follows the choice, which the owner may refuse to change
class ModeSwitch extends StatelessWidget {
  const ModeSwitch({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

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

  Widget _bar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: _target,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: double.infinity,
            height: _height,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(NumerRadius.full),
            ),
            child: _thumb(scheme),
          ),
          Row(
            children: [
              for (final (index, label) in labels.indexed)
                Expanded(child: _label(context, index, label)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _thumb(ColorScheme scheme) => Padding(
    padding: const EdgeInsets.all(NumerSpace.xs),
    child: SpringValue(
      value: selected / (labels.length - 1),
      spring: NumerSpring.pop,
      builder: (context, place) => FractionallySizedBox(
        // the spring may pass the end, the thumb may not
        alignment: Alignment(place.clamp(0, 1) * 2 - 1, 0),
        widthFactor: 1 / labels.length,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(NumerRadius.full),
          ),
          child: const SizedBox.expand(),
        ),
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
        height: _target,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: NumerSpace.sm),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: AnimatedDefaultTextStyle(
            duration: NumerMotion.of(context, NumerMotion.fast),
            style: context.text.itemStrong.copyWith(
              color: isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
