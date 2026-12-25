import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../weeks/week_builder.dart';
import '../data/class_timetable.dart';
import 'class_texts.dart';

const buildDetailHeight = 72.0;
const buildKindsHeight = 48.0;
const _maxScale = 1.2;

// the class being placed, the arrows go through sections at the same time
class PartDetail extends StatelessWidget {
  const PartDetail({
    super.key,
    required this.builder,
    required this.shown,
    required this.seatsAt,
    required this.today,
  });

  final WeekBuilder builder;

  // when the registrar counted the seats
  final DateTime seatsAt;
  final DateTime today;
  final BuiltClass shown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final section = shown.section;
    final hasMore = shown.spot.sections.length > 1;
    return _Turner(
      title: _time(context, l10n, section),
      under: [
        [
          section.id,
          if (section.teachers.isNotEmpty) section.teachers,
        ].join(', '),
        ?seatsTextAt(context, section, at: seatsAt, today: today),
      ],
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
  final List<String> under;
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
                  for (final line in under)
                    Text(
                      line,
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      softWrap: false,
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
