import 'dart:math';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../models/habit_progress.dart';
import 'habit_form_parts.dart';

// hours, minutes and mostly seconds, each with an arrow above and below
class HabitTimeBoxes extends StatelessWidget {
  const HabitTimeBoxes({
    super.key,
    required this.seconds,
    required this.onChanged,
    this.most = maxHabitSeconds,
    this.hasSeconds = true,
  });

  final double seconds;
  final ValueChanged<double>? onChanged;
  final double most;
  final bool hasSeconds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = seconds.round();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _box(context, total ~/ 3600, l10n.sessionHours, 3600),
        const SizedBox(width: NumerSpace.lg),
        _box(context, total % 3600 ~/ 60, l10n.sessionMinutes, 60),
        if (hasSeconds) ...[
          const SizedBox(width: NumerSpace.lg),
          _box(context, total % 60, l10n.sessionSeconds, 1),
        ],
      ],
    );
  }

  Widget _box(BuildContext context, int shown, String unit, double step) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Flexible(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 80),
        child: Column(
          children: [
            _arrow(
              context,
              Icons.keyboard_arrow_up_rounded,
              l10n.habitMoreUnit(unit),
              step,
            ),
            Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(NumerRadius.field),
              ),
              child: FittedBox(
                child: Text(
                  '$shown'.padLeft(2, '0'),
                  semanticsLabel: '$shown $unit',
                  style: context.text.figure,
                ),
              ),
            ),
            _arrow(
              context,
              Icons.keyboard_arrow_down_rounded,
              l10n.habitFewerUnit(unit),
              -step,
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(unit, style: context.text.label),
            ),
          ],
        ),
      ),
    );
  }

  Widget _arrow(BuildContext context, IconData icon, String label, double by) {
    final next = min(most, max(0.0, seconds + by));
    final onChanged = this.onChanged;
    final canMove = onChanged != null && next != seconds;
    return HabitHoldButton(
      label: label,
      onStep: canMove ? () => onChanged(next) : null,
      child: SizedBox(
        height: 48,
        width: double.infinity,
        child: Icon(
          icon,
          color: Theme.of(
            context,
          ).colorScheme.primary.withValues(alpha: canMove ? 1 : 0.38),
        ),
      ),
    );
  }
}
