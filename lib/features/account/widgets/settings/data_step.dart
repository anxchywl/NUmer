import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/value_row.dart';

import 'settings_step.dart';

// null while it syncs
String? watchSyncLabel(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final sync = context.watch<SyncService>();
  return switch (sync.status) {
    SyncStatus.syncing => null,
    SyncStatus.offline => l10n.settingsOffline,
    SyncStatus.upToDate =>
      sync.hasParkedRecords ? l10n.settingsPartlySynced : l10n.settingsSynced,
  };
}

class DataStep extends StatelessWidget {
  const DataStep({
    super.key,
    required this.isSigningOut,
    required this.onExport,
    required this.onSignOut,
    required this.onDelete,
  });

  final bool isSigningOut;
  final VoidCallback onExport;
  final VoidCallback onSignOut;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isSyncing = context.watch<SyncService>().status == SyncStatus.syncing;
    return SettingsStepBody(
      title: l10n.data,
      children: [
        ValueRow(
          title: l10n.settingsSync,
          value: l10n.settingsSyncNow,
          isLoading: isSyncing,
          onTap: isSyncing
              ? null
              : () => context.read<SyncService>().syncNow(full: true),
        ),
        ValueRow(
          title: l10n.exportToCalendar,
          value: l10n.export,
          onTap: isSigningOut ? null : onExport,
        ),
        const SizedBox(height: NumerSpace.lg),
        TextButton(
          onPressed: isSigningOut ? null : onSignOut,
          child: NumerButtonChild(
            label: l10n.signOut,
            loading: isSigningOut,
            loadingHint: l10n.loadingHint,
          ),
        ),
        TextButton(
          style: NumerTheme.destructive(Theme.of(context).colorScheme).copyWith(
            // words alone, the filled one comes with the question
            backgroundBuilder: (_, _, child) => child!,
          ),
          onPressed: isSigningOut ? null : onDelete,
          child: Text(l10n.deleteAccount),
        ),
      ],
    );
  }
}
