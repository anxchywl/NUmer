import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const _touchHeight = 48.0;

// drawn low but touched at full height
class CreditsPill extends StatelessWidget {
  const CreditsPill({super.key, required this.credits, required this.onTap});

  final double credits;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NumerPressable(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _touchHeight),
      child: Center(widthFactor: 1, child: CreditsPillFace(credits: credits)),
    ),
  );
}

class CreditsPillFace extends StatelessWidget {
  const CreditsPillFace({super.key, required this.credits});

  final double credits;

  // what a row beside it leaves free
  static double widthOf(BuildContext context, double credits) {
    final painter = TextPainter(
      text: TextSpan(
        text: _label(context, credits),
        style: context.text.labelStrong,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width + NumerSpace.sm * 2;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: NumerSpace.sm, vertical: 3),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(NumerRadius.md),
    ),
    child: Text(_label(context, credits), style: context.text.labelStrong),
  );

  static String _label(BuildContext context, double credits) =>
      AppLocalizations.of(context)!.homeGpaCredits(
        credits,
        credits.toStringAsFixed(credits % 1 == 0 ? 0 : 1),
      );
}
