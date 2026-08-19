import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'spring_in.dart';

const _emptyHeight = 4.0;
const _emptyRadius = Radius.circular(2);

// one bar for each value, all of them as tall as their share of the full one
class BarRow extends StatelessWidget {
  const BarRow({
    super.key,
    required this.values,
    required this.full,
    required this.height,
    required this.barWidth,
    this.accent,
    this.labels,
    this.semanticLabels,
    this.selected,
    this.onTap,
    this.onSlide,
  });

  final List<int> values;

  // the value that fills the height
  final int full;
  final double height;
  final double barWidth;

  // the one bar in the accent colour
  final int? accent;
  final List<String>? labels;
  final List<String>? semanticLabels;

  // the others step back behind it
  final int? selected;
  final ValueChanged<int>? onTap;

  // a finger that moves over the bars, the page still scrolls under it
  final ValueChanged<int>? onSlide;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, value) in values.indexed)
          Expanded(child: _slot(context, index, value)),
      ],
    );
    final onSlide = this.onSlide;
    if (onSlide == null) return row;
    return LayoutBuilder(
      builder: (context, constraints) {
        void slide(Offset position) => onSlide(
          (position.dx / constraints.maxWidth * values.length).floor().clamp(
            0,
            values.length - 1,
          ),
        );
        return GestureDetector(
          onHorizontalDragStart: (details) => slide(details.localPosition),
          onHorizontalDragUpdate: (details) => slide(details.localPosition),
          child: row,
        );
      },
    );
  }

  Widget _slot(BuildContext context, int index, int value) {
    final labels = this.labels;
    final onTap = this.onTap;
    final column = Column(
      children: [
        SizedBox(
          height: height,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: _bar(context, index, value),
          ),
        ),
        if (labels != null) ...[
          const SizedBox(height: NumerSpace.sm),
          // a label of a crowded row may be wider than its bar
          SizedBox(
            height: MediaQuery.textScalerOf(context).scale(18),
            child: OverflowBox(
              maxWidth: double.infinity,
              child: Text(
                labels[index],
                style: index == selected
                    ? context.text.label.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : context.text.label,
              ),
            ),
          ),
        ],
      ],
    );
    if (onTap == null) return column;
    return Semantics(
      selected: selected == null ? null : index == selected,
      child: NumerPressable(
        onTap: () => onTap(index),
        semanticLabel: semanticLabels?[index],
        child: column,
      ),
    );
  }

  Widget _bar(BuildContext context, int index, int value) {
    final colors = Theme.of(context).colorScheme;
    final isEmpty = value <= 0;
    final color = index == (selected ?? accent)
        ? colors.primary
        : isEmpty
        ? colors.outlineVariant
        : colors.onSurfaceVariant.withValues(
            alpha: selected == null ? 0.6 : 0.3,
          );
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(barWidth, constraints.maxWidth * 0.7);
        final top = isEmpty ? _emptyRadius : Radius.circular(width / 3);
        return SpringIn(
          value: isEmpty
              ? _emptyHeight
              : math.max(_emptyHeight + 2, value / math.max(1, full) * height),
          from: _emptyHeight,
          builder: (context, shown) => TweenAnimationBuilder(
            tween: ColorTween(end: color),
            duration: NumerMotion.of(context, NumerMotion.fast),
            builder: (context, color, _) => Container(
              width: width,
              height: shown.clamp(0, height),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.vertical(
                  top: top,
                  bottom: isEmpty ? _emptyRadius : Radius.circular(width / 6),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
