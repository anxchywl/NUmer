import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/data/calendar_days.dart';

import 'home_header_layout.dart';

const _dot = 10.0;
const _ring = 1.5;

// the last seven days, today at the right edge
class HomeStreakDays extends StatelessWidget {
  const HomeStreakDays({
    super.key,
    required this.layout,
    required this.progress,
    required this.pitch,
    required this.today,
    required this.studied,
  });

  final HomeHeaderLayout layout;
  final double progress;
  final double pitch;
  final DateTime today;

  // counted back from today
  final List<bool> studied;

  @override
  Widget build(BuildContext context) {
    final opacity = homeHeaderFade(progress, 2.2);
    if (opacity == 0) return const SizedBox.shrink();
    return Positioned(
      right: 0,
      top: layout.y(36) - 16 * progress,
      child: FadeTransition(
        opacity: AlwaysStoppedAnimation(opacity),
        child: Row(
          children: [
            for (var back = studied.length - 1; back >= 0; back--)
              _day(context, back),
          ],
        ),
      ),
    );
  }

  Widget _day(BuildContext context, int back) {
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final letter = DateFormat('EEEEE', locale).format(today.addDays(-back));
    final micro = context.text.micro;
    return SizedBox(
      width: pitch,
      child: Column(
        children: [
          Text(
            letter,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.visible,
            style: back == 0
                ? micro.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  )
                : micro,
          ),
          SizedBox(height: 6 * layout.textScale),
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: studied[back] ? scheme.primary : null,
              border: studied[back]
                  ? null
                  : Border.all(color: scheme.outline, width: _ring),
            ),
            child: const SizedBox.square(dimension: _dot),
          ),
        ],
      ),
    );
  }
}
