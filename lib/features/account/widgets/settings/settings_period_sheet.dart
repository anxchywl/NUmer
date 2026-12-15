import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';

String studyPeriodLabel(AppLocalizations l10n, HomeSummaryRange range) =>
    switch (range) {
      HomeSummaryRange.off => l10n.off,
      HomeSummaryRange.today => l10n.currentDay,
      HomeSummaryRange.week => l10n.thisWeekShort,
      HomeSummaryRange.month => l10n.thisMonthShort,
      HomeSummaryRange.year => l10n.thisYearShort,
      HomeSummaryRange.allTime => l10n.overall,
    };

Future<HomeSummaryRange?> showStudyPeriodSheet(
  BuildContext context,
  HomeSummaryRange selected,
) {
  return showNumerFormSheet<HomeSummaryRange>(
    context,
    builder: (_) => _PeriodSheet(selected: selected),
  );
}

// rows pad themselves, so this skips the padded body of a numer sheet
class _PeriodSheet extends StatelessWidget {
  const _PeriodSheet({required this.selected});

  final HomeSummaryRange selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
              child: Text(
                l10n.displayTotalStudyTime,
                style: context.text.sectionTitle,
              ),
            ),
            const SizedBox(height: NumerSpace.sm),
            for (final range in HomeSummaryRange.values) _row(context, range),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, HomeSummaryRange range) {
    final isSelected = range == selected;
    return MergeSemantics(
      child: Semantics(
        selected: isSelected,
        child: NumerRow(
          title: studyPeriodLabel(AppLocalizations.of(context)!, range),
          trailing: isSelected
              ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
              : null,
          onTap: () => Navigator.pop(context, range),
        ),
      ),
    );
  }
}
