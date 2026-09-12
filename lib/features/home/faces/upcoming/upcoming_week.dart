import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/data/calendar_days.dart';

import '../home_face_frame.dart';
import 'upcoming_texts.dart';

const _week = 7;

// one of seven days from today, one with something planned stands out
class _Day {
  _Day(BuildContext context, UpcomingTexts texts, int ahead) {
    final data = texts.data;
    final colors = Theme.of(context).colorScheme;
    final date = data.now.startOfDay.addDays(ahead);
    final isPlanned = data.items.any((item) => data.daysUntil(item) == ahead);
    final isToday = ahead == 0;
    name = toBeginningOfSentenceCase(
      DateFormat.E(texts.l10n.localeName).format(date),
    );
    number = '${date.day}';
    style = context.text.label.copyWith(
      color: isPlanned
          ? isToday
                ? colors.primary
                : colors.onSurfaceVariant
          : isToday
          ? colors.onSurface
          : colors.outline,
    );
  }

  late final String name;
  late final String number;
  late final TextStyle style;
}

// under each other, beside the plan of the large tile
class UpcomingDays extends StatelessWidget {
  const UpcomingDays({super.key, required this.texts});

  final UpcomingTexts texts;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 56,
      child: Column(
        children: [
          for (var ahead = 0; ahead < _week; ahead++)
            Expanded(
              child: HomeFaceBounce(child: _row(_Day(context, texts, ahead))),
            ),
        ],
      ),
    ),
  );

  Widget _row(_Day day) => Row(
    children: [
      Expanded(
        child: Text(day.name, maxLines: 1, softWrap: false, style: day.style),
      ),
      Text(day.number, style: day.style),
    ],
  );
}

// side by side, along the bottom of an empty tile
class UpcomingWeek extends StatelessWidget {
  const UpcomingWeek({super.key, required this.texts});

  final UpcomingTexts texts;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      children: [
        for (var ahead = 0; ahead < _week; ahead++)
          Expanded(
            child: HomeFaceBounce(child: _column(_Day(context, texts, ahead))),
          ),
      ],
    ),
  );

  Widget _column(_Day day) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Column(
      children: [
        Text(day.name, style: day.style),
        Text(day.number, style: day.style),
      ],
    ),
  );
}
