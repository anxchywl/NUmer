import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';
import 'package:numer_app/shared/widgets/bar_row.dart';
import 'package:numer_app/shared/widgets/figure_text.dart';

import '../models/stats_models.dart';
import '../stats_labels.dart';

const _barsHeight = 120.0;

// a short day does not fill the chart
const _leastFull = 60 * 60;

class PeriodTotal extends StatelessWidget {
  const PeriodTotal({
    super.key,
    required this.period,
    this.bar,
    required this.now,
  });

  final StatsPeriod period;
  final DateTime now;

  // the chosen column, the whole period without one
  final StatsBar? bar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bar = this.bar;
    final about = bar == null
        ? comparison(l10n, period)
        : barName(l10n, period.range, bar.date, now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FigureText(
          parts: durationParts(l10n, bar?.seconds ?? period.total),
          numberStyle: context.text.figure,
          unitStyle: context.text.heading,
        ),
        // empty it keeps its place, a chosen column writes there
        Padding(
          padding: const EdgeInsets.only(top: NumerSpace.xs),
          child: Text(
            about ?? '',
            style: context.text.item.copyWith(
              fontWeight: FontWeight.w400,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class PeriodBars extends StatelessWidget {
  const PeriodBars({
    super.key,
    required this.period,
    required this.now,
    required this.selected,
    required this.onTap,
    required this.onSlide,
  });

  final StatsPeriod period;
  final DateTime now;
  final StatsBar? selected;
  final ValueChanged<StatsBar> onTap;
  final ValueChanged<StatsBar> onSlide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bars = period.bars;
    final range = period.range;
    final seconds = [for (final bar in bars) bar.seconds];
    final selected = this.selected;
    return BarRow(
      // a new period starts from the floor again
      key: ValueKey((range, period.start)),
      values: seconds,
      full: math.max(_leastFull, seconds.reduce(math.max)),
      height: _barsHeight,
      barWidth: 24,
      accent: period.shift != 0
          ? null
          : range == Range.year
          ? now.month - 1
          : now.calendarDaysSince(period.start),
      labels: [for (final bar in bars) barLabel(l10n, range, bar.date)],
      semanticLabels: [
        for (final bar in bars)
          '${barName(l10n, range, bar.date, now)}, '
              '${formatDuration(l10n, bar.seconds)}',
      ],
      selected: selected == null ? null : bars.indexOf(selected),
      onTap: (index) => onTap(bars[index]),
      onSlide: (index) => onSlide(bars[index]),
    );
  }
}
