import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/mode_switch.dart';

import '../models/stats_models.dart';
import '../stats_labels.dart';

class PeriodRangeControl extends StatelessWidget {
  const PeriodRangeControl({
    super.key,
    required this.range,
    required this.onSetRange,
  });

  final Range range;
  final ValueChanged<Range> onSetRange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ModeSwitch(
      labels: [
        for (final range in Range.values)
          switch (range) {
            Range.week => l10n.week,
            Range.month => l10n.month,
            Range.year => l10n.year,
          },
      ],
      selected: range.index,
      onSelect: (index) {
        if (index == range.index) return;
        HapticFeedback.selectionClick();
        onSetRange(Range.values[index]);
      },
    );
  }
}

class PeriodNavigator extends StatelessWidget {
  const PeriodNavigator({
    super.key,
    required this.period,
    required this.onPrevious,
    required this.onNext,
  });

  final StatsPeriod period;

  // null at the first and at the running period
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: Text(periodTitle(l10n, period), style: context.text.label),
        ),
        _step(
          context,
          previousLabel(l10n, period.range),
          Icons.chevron_left,
          onPrevious,
        ),
        _step(
          context,
          nextLabel(l10n, period.range),
          Icons.chevron_right,
          onNext,
        ),
      ],
    );
  }

  Widget _step(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback? onTap,
  ) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return NumerIconAction(
      tooltip: label,
      onPressed: onTap,
      icon: Icon(
        icon,
        color: onTap == null ? color.withValues(alpha: 0.38) : color,
      ),
    );
  }
}
