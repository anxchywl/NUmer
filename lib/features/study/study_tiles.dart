import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';
import 'package:numer_app/shared/widgets/bar_row.dart';
import 'package:numer_app/shared/widgets/figure_text.dart';
import 'package:numer_app/shared/widgets/spring_in.dart';

import 'study_overview.dart';

const _height = 170.0;
const _barsHeight = 48.0;

// a day this long fills its bar, unless a longer one is there
const _fullDay = 2 * 60 * 60;

// the tiles of home keep to the same limit
const _maxTextScale = 1.15;

class GpaTile extends StatelessWidget {
  const GpaTile({super.key, required this.overview, required this.onTap});

  final GradesOverview overview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gpa = overview.current?.gpa;
    final target = overview.target;
    final goal = target == null
        ? null
        : '${l10n.homeGpaTarget} ${formatGpa(l10n.localeName, target)}';
    return _Tile(
      onTap: onTap,
      label: [
        l10n.moduleGradusTitle,
        if (gpa == null)
          l10n.homeGpaNone
        else
          '${formatGpa(l10n.localeName, gpa)} ${gpaLetter(gpa)}',
        ?goal,
      ].join(', '),
      children: [
        Text(l10n.moduleGradusTitle, style: context.text.label),
        const Spacer(),
        if (gpa == null)
          Text(l10n.homeGpaNone, style: context.text.heading)
        else
          _figure(context, l10n, gpa),
        if (goal != null)
          Text(
            goal,
            style: context.text.label.copyWith(fontWeight: FontWeight.w400),
          ),
      ],
    );
  }

  Widget _figure(BuildContext context, AppLocalizations l10n, double gpa) {
    final colors = Theme.of(context).colorScheme;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: NumerSpace.sm,
        children: [
          Text(
            formatGpa(l10n.localeName, gpa),
            style: context.text.figureLarge.copyWith(color: colors.primary),
          ),
          Text(
            gpaLetter(gpa),
            style: context.text.figureSmall.copyWith(
              fontWeight: FontWeight.w500,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class WeekTile extends StatelessWidget {
  const WeekTile({
    super.key,
    required this.week,
    required this.now,
    required this.onTap,
  });

  final StudyWeek week;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _Tile(
      onTap: onTap,
      label: '${l10n.homeWeekTitle}, ${formatDuration(l10n, week.total)}',
      children: [
        Text(l10n.homeWeekTitle, style: context.text.label),
        const SizedBox(height: NumerSpace.xs),
        SpringIn(
          value: week.total.toDouble(),
          builder: (context, seconds) => FigureText(
            parts: durationParts(l10n, math.max(0, seconds.round())),
            numberStyle: context.text.figure,
            unitStyle: context.text.heading,
          ),
        ),
        const Spacer(),
        BarRow(
          values: week.days,
          full: math.max(_fullDay, week.days.reduce(math.max)),
          height: _barsHeight,
          barWidth: 12,
          accent: week.todayIndex(now),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.onTap,
    required this.children,
    required this.label,
  });

  final VoidCallback onTap;
  final List<Widget> children;
  final String label;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: _maxTextScale,
    child: NumerPressable(
      onTap: onTap,
      style: NumerPressStyle.tile,
      semanticLabel: label,
      child: Container(
        height: _height,
        padding: const EdgeInsets.all(NumerSpace.lg),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(NumerRadius.tile),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}
