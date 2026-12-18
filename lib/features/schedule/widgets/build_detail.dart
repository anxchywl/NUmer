import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../build/week_builder.dart';
import '../data/class_timetable.dart';
import 'class_texts.dart';
import 'day_classes.dart';

const buildDetailHeight = 72.0;
const _maxScale = 1.2;

// which of the weeks is shown and how many of its classes have no seat
class WeekTurner extends StatelessWidget {
  const WeekTurner({super.key, required this.builder});

  final WeekBuilder builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final full = builder.fullCount;
    return _Turner(
      title: l10n.buildWeekOf(builder.at + 1, builder.count),
      under: full == 0 ? '' : l10n.buildFull(full),
      before: l10n.buildWeekBefore,
      after: l10n.buildWeekAfter,
      onBefore: builder.at > 0 ? () => builder.turn(-1) : null,
      onAfter: builder.at < builder.count - 1 ? () => builder.turn(1) : null,
    );
  }
}

// the class being placed, the arrows go through sections at the same time
class PartDetail extends StatelessWidget {
  const PartDetail({super.key, required this.builder, required this.shown});

  final WeekBuilder builder;
  final BuiltClass shown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final section = shown.section;
    final hasMore = shown.spot.sections.length > 1;
    return _Turner(
      title: _time(context, l10n, section),
      under: [
        section.id,
        if (section.teachers.isNotEmpty) section.teachers,
        ?seatsText(l10n, section),
      ].join(', '),
      before: l10n.buildSectionBefore,
      after: l10n.buildSectionAfter,
      hasArrows: hasMore,
      onBefore: hasMore ? () => builder.turnSection(-1) : null,
      onAfter: hasMore ? () => builder.turnSection(1) : null,
    );
  }

  String _time(
    BuildContext context,
    AppLocalizations l10n,
    ClassSection section,
  ) {
    final lines = meetLines(context, section.meets);
    if (lines.isEmpty) return l10n.scheduleNoTime;
    return [
      for (final line in lines) '${line.days} ${clockText(line.meet.from)}',
    ].join(', ');
  }
}

class _Turner extends StatelessWidget {
  const _Turner({
    required this.title,
    required this.under,
    required this.before,
    required this.after,
    required this.onBefore,
    required this.onAfter,
    this.hasArrows = true,
  });

  final String title;
  final String under;
  final String before;
  final String after;
  final VoidCallback? onBefore;
  final VoidCallback? onAfter;
  final bool hasArrows;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: NumerSpace.sm),
    child: Row(
      children: [
        _arrow(Icons.chevron_left_rounded, before, onBefore),
        Expanded(
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: _maxScale,
            child: Semantics(
              liveRegion: true,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(title, style: context.text.heading),
                  ),
                  if (under.isNotEmpty)
                    Text(
                      under,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      style: context.text.label,
                    ),
                ],
              ),
            ),
          ),
        ),
        _arrow(Icons.chevron_right_rounded, after, onAfter),
      ],
    ),
  );

  // without use it keeps its place, so the text does not move
  Widget _arrow(IconData icon, String tooltip, VoidCallback? onPressed) =>
      Visibility.maintain(
        visible: hasArrows && onPressed != null,
        child: NumerIconAction(
          icon: Icon(icon),
          tooltip: tooltip,
          onPressed: onPressed,
        ),
      );
}

// a line in the middle instead of a week
class BuildNote extends StatelessWidget {
  const BuildNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: scheduleSide),
    child: Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: context.text.heading,
      ),
    ),
  );
}
