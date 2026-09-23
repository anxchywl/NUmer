import 'dart:math';

import 'package:flutter/material.dart';

import '../tokens/numer_motion.dart';
import '../tokens/numer_space.dart';
import '../tokens/numer_spring.dart';
import '../tokens/numer_text.dart';
import '../tokens/numer_tile_text.dart';
import 'numer_choice_mark.dart';
import 'numer_pressable.dart';
import 'numer_spring_value.dart';

const double _height = 48;

// the line follows the choice, which the owner may refuse to change
class NumerModeSwitch extends StatelessWidget {
  const NumerModeSwitch({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
    this.color,
  });

  final List<String> labels;
  // below zero while none of them is chosen
  final int selected;
  final ValueChanged<int> onSelect;

  // of the line, the accent without one
  final Color? color;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final words = _words(context);
      final total = words.reduce((a, b) => a + b);
      final room = constraints.maxWidth - labels.length * 2 * NumerSpace.sm;
      final fit = min(1.0, room / total);
      // the same gap between any two words, half of it at the ends
      final gap = (constraints.maxWidth - total * fit) / labels.length;
      return MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(_scale(context) * fit)),
        child: Builder(
          builder: (context) =>
              _bar(context, [for (final word in words) word * fit + gap]),
        ),
      );
    },
  );

  double _scale(BuildContext context) {
    final size = context.text.itemStrong.fontSize!;
    return MediaQuery.textScalerOf(context).scale(size) / size;
  }

  List<double> _words(BuildContext context) {
    final style = DefaultTextStyle.of(
      context,
    ).style.merge(context.text.itemStrong);
    return [for (final label in labels) _width(context, label, style)];
  }

  double _width(BuildContext context, String label, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: TextScaler.linear(_scale(context)),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  Widget _bar(BuildContext context, List<double> slots) {
    return SizedBox(
      height: _height,
      child: Stack(
        children: [
          Row(
            children: [
              for (final (index, label) in labels.indexed)
                // the widths share the row, rounding cannot overflow it
                Expanded(
                  flex: max(1, (slots[index] * 100).round()),
                  child: _label(context, index, label),
                ),
            ],
          ),
          if (selected >= 0)
            Positioned.fill(
              top: null,
              bottom: NumerSpace.xs,
              child: IgnorePointer(child: _mark(_centre(slots))),
            ),
        ],
      ),
    );
  }

  double _centre(List<double> slots) =>
      slots.take(selected).fold(slots[selected] / 2, (sum, slot) => sum + slot);

  Widget _mark(double centre) => NumerSpringValue(
    value: centre,
    spring: NumerSpring.pop,
    builder: (context, place) => Align(
      alignment: Alignment.centerLeft,
      heightFactor: 1,
      child: Transform.translate(
        offset: Offset(place - NumerChoiceMark.width / 2, 0),
        child: NumerChoiceMark(color: color),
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
