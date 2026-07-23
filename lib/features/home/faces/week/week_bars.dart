import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/spring_in.dart';

import 'week_face_data.dart';

const _height = 48.0;
const _fullDay = 2 * 60 * 60;

class WeekBars extends StatelessWidget {
  const WeekBars({super.key, required this.data, required this.onOpen});

  final WeekFaceData data;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final longest = math.max(_fullDay, data.thisWeek.reduce(math.max));
    return SizedBox(
      height: _height,
      child: Row(
        children: [
          for (final (index, seconds) in data.thisWeek.indexed) ...[
            if (index > 0) const SizedBox(width: 6),
            Expanded(child: _day(context, index, seconds, longest)),
          ],
        ],
      ),
    );
  }

  Widget _day(BuildContext context, int index, int seconds, int longest) {
    final colors = Theme.of(context).colorScheme;
    final isStudied = seconds > 0;
    final height = isStudied
        ? math.max(6.0, (seconds / longest * _height).roundToDouble())
        : 4.0;
    final color = index == data.todayOfWeek
        ? colors.primary
        : isStudied
        ? colors.onSurfaceVariant.withValues(alpha: 0.6)
        : colors.outlineVariant;
    return NumerPressable(
      onTap: onOpen,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SpringIn(
          value: height,
          from: 4,
          builder: (context, shown) => Container(
            width: 12,
            height: math.max(0, shown),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(isStudied ? 6 : 2),
                bottom: Radius.circular(isStudied ? 3 : 2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
