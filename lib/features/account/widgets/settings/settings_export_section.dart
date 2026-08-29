import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/l10n/app_localizations.dart';

class SettingsExportSection extends StatelessWidget {
  const SettingsExportSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: NumerSpace.xl),
      child: NumerBlock(
        children: [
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
    showNumerCappedSheet<void>(
      context: context,
      scrolls: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ExportSessionSheet(),
    );
  }
}
