import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'settings_switch_row.dart';

class SettingsSwitchesSection extends StatelessWidget {
  const SettingsSwitchesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: NumerSpace.xl),
      child: NumerBlock(
        children: [
          SettingsSwitchRow(
            title: l10n.quickNotes,
            subtitle: l10n.quickNotesDescription,
            value: state.quickNotesEnabled,
            onChanged: state.setQuickNotesEnabled,
          ),
          SettingsSwitchRow(
            title: l10n.eisenhowerMatrix,
            subtitle: l10n.eisenhowerMatrixDescription,
            value: state.eisenhowerMatrixEnabled,
            onChanged: state.setEisenhowerMatrixEnabled,
          ),
          NumerRow(
            title: l10n.exportToCalendar,
            subtitle: l10n.exportToCalendarSubtitle,
            showChevron: true,
            onTap: () => _showExportSheet(context),
          ),
        ],
      ),
    );
  }

  void _showExportSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ExportSessionSheet(),
    );
  }
}
