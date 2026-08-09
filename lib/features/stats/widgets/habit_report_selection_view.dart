import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/habits/habits.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/mode_switch.dart';

import '../stats_labels.dart';

const _formats = ['csv', 'excel'];

class HabitReportSelectionView extends StatelessWidget {
  const HabitReportSelectionView({
    super.key,
    required this.selectedMonth,
    required this.selectedFormat,
    required this.onMonthChanged,
    required this.onFormatChanged,
  });

  final DateTime selectedMonth;
  final String selectedFormat;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<String> onFormatChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final month = selectedMonth;
    final canGoBack = month.isAfter(DateTime(2025));
    final canGoOn = month.isBefore(DateTime(now.year, now.month));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            HabitArrow(
              label: l10n.habitPreviousMonth,
              icon: Icons.chevron_left_rounded,
              onTap: canGoBack
                  ? () => onMonthChanged(DateTime(month.year, month.month - 1))
                  : null,
            ),
            Expanded(
              child: Text(
                '${monthName(l10n, month.month)} ${month.year}',
                textAlign: TextAlign.center,
                style: context.text.heading,
              ),
            ),
            HabitArrow(
              label: l10n.habitNextMonth,
              icon: Icons.chevron_right_rounded,
              onTap: canGoOn
                  ? () => onMonthChanged(DateTime(month.year, month.month + 1))
                  : null,
            ),
          ],
        ),
        const SizedBox(height: NumerSpace.xl),
        Text(l10n.exportFormat, style: context.text.labelStrong),
        const SizedBox(height: NumerSpace.sm),
        ModeSwitch(
          labels: [l10n.exportFormatCSV, l10n.exportFormatExcel],
          selected: _formats.indexOf(selectedFormat),
          onSelect: (index) {
            HapticFeedback.selectionClick();
            onFormatChanged(_formats[index]);
          },
        ),
      ],
    );
  }
}
