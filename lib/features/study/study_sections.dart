import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';
import 'package:numer_app/shared/widgets/bar_row.dart';
import 'package:numer_app/shared/widgets/figure_text.dart';
import 'package:numer_app/shared/widgets/spring_in.dart';

import 'semester_study.dart';

const _barsHeight = 48.0;
const _barPitch = 14.0;
const _barWidth = 8.0;

class GpaSection extends StatelessWidget {
  const GpaSection({super.key, required this.semester, required this.onTap});

  final SemesterResult? semester;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gpa = semester?.gpa;
    final credits = switch (semester?.credits) {
      final credits? when credits > 0 => formatCredits(l10n, credits),
      _ => null,
    };
    return _Section(
      onTap: onTap,
      label: [
        l10n.moduleGradusTitle,
        if (gpa == null)
          l10n.homeGpaNone
        else
          '${formatGpa(l10n.localeName, gpa)} ${gpaLetter(gpa)}',
        ?credits,
      ].join(', '),
      children: [
        Text(
          l10n.moduleGradusTitle,
          textAlign: TextAlign.center,
          style: context.text.heading,
        ),
        const SizedBox(height: NumerSpace.xs),
        if (gpa == null)
          Text(
            l10n.homeGpaNone,
            textAlign: TextAlign.center,
            style: context.text.item,
          )
        else
          _figure(context, l10n, gpa),
        if (credits != null)
          Text(
            credits,
            textAlign: TextAlign.center,
            style: context.text.label.copyWith(fontWeight: FontWeight.w400),
          ),
      ],
    );
  }

  Widget _figure(BuildContext context, AppLocalizations l10n, double gpa) {
    final colors = Theme.of(context).colorScheme;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: NumerSpace.sm,
        children: [
          SpringIn(
            value: gpa,
            from: gpa,
            builder: (context, shown) => Text(
              formatGpa(l10n.localeName, math.max(0, shown)),
              style: context.text.figureLarge.copyWith(color: colors.primary),
            ),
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

// a semester that is over, a bar for each stretch of weeks
class SemesterTimeSection extends StatelessWidget {
  const SemesterTimeSection({super.key, required this.study});

  final SemesterStudy study;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = l10n.studyWholeSemester;
    final bars = study.bars;
    return _Section(
      label: '$title, ${formatDuration(l10n, study.total)}',
      children: [
        Text(title, style: context.text.heading),
        const SizedBox(height: NumerSpace.xs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: NumerSpace.lg,
          children: [
            Expanded(
              child: SpringIn(
                value: study.total.toDouble(),
                builder: (context, shown) => FigureText(
                  parts: durationParts(l10n, math.max(0, shown.round())),
                  numberStyle: context.text.figure,
                  unitStyle: context.text.heading,
                ),
              ),
            ),
            // a single bar compares with nothing
            if (bars.length > 1)
              SizedBox(
                width: bars.length * _barPitch,
                child: BarRow(
                  values: bars,
                  full: bars.reduce(math.max),
                  height: _barsHeight,
                  barWidth: _barWidth,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.children, required this.label, this.onTap});

  // null for one that only shows
  final VoidCallback? onTap;
  final List<Widget> children;
  final String label;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: NumerSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
    if (onTap == null) {
      return Semantics(label: label, excludeSemantics: true, child: content);
    }
    return NumerPressable(
      onTap: onTap,
      style: NumerPressStyle.tile,
      semanticLabel: label,
      child: content,
    );
  }
}
