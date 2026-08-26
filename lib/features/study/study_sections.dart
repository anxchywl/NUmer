import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/spring_in.dart';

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
    return NumerPressable(
      onTap: onTap,
      style: NumerPressStyle.tile,
      semanticLabel: [
        l10n.moduleGradusTitle,
        if (gpa == null)
          l10n.homeGpaNone
        else
          '${formatGpa(l10n.localeName, gpa)} ${gpaLetter(gpa)}',
        ?credits,
      ].join(', '),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NumerSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
        ),
      ),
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
