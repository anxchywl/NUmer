import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'settings_period_sheet.dart';
import 'settings_segment.dart';

class SettingsDisplaySection extends StatelessWidget {
  const SettingsDisplaySection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<AppState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumerSection(
          title: l10n.displayTotalStudyTime,
          child: NumerBlock(
            children: [
              NumerRow(
                title: l10n.studyTimePeriod,
                value: studyPeriodLabel(l10n, state.homeSummaryRange),
                showChevron: true,
                onTap: () => _pickPeriod(context),
              ),
            ],
          ),
        ),
        NumerSection(
          title: l10n.displayProgressBar,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
            child: _progressSelector(l10n, state),
          ),
        ),
      ],
    );
  }

  Future<void> _pickPeriod(BuildContext context) async {
    final state = context.read<AppState>();
    final picked = await showStudyPeriodSheet(context, state.homeSummaryRange);
    if (picked == null || picked == state.homeSummaryRange) return;
    HapticFeedback.selectionClick();
    await state.setHomeSummaryRange(picked);
  }

  Widget _progressSelector(AppLocalizations l10n, AppState state) {
    return SettingsSegments<ProgressView>(
      segments: [
        settingsSegment(ProgressView.off, l10n.off),
        settingsSegment(ProgressView.day, l10n.dayGoalLabel),
        settingsSegment(ProgressView.week, l10n.weekGoalLabel),
      ],
      selected: state.progressView,
      onSelected: (view) {
        HapticFeedback.selectionClick();
        state.setProgressView(view);
      },
    );
  }
}
