import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../delete_account_sheet.dart';
import 'settings_delete_warning.dart';

class SettingsDeleteSection extends StatelessWidget {
  const SettingsDeleteSection({super.key, required this.hostContext});

  // the tile can be disposed while the keyboard is up, so the flow runs on the screen
  final BuildContext hostContext;

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AuthController>().isBusy;
    final l10n = AppLocalizations.of(context)!;
    final error = Theme.of(context).colorScheme.error;
    return NumerBlock(
      children: [
        NumerRow(
          leading: Icon(Icons.delete_outline, color: error),
          title: l10n.deleteAccount,
          subtitle: l10n.deleteAccountSubtitle,
          onTap: busy ? null : () => _confirmDeleteAccount(hostContext),
        ),
      ],
    );
  }
}

Future<void> _confirmDeleteAccount(BuildContext context) async {
  final auth = context.read<AuthController>();
  final appState = context.read<AppState>();
  final syncService = context.read<SyncService>();
  final upcoming = context.read<UpcomingStore>();
  final uid = auth.currentUser?.uid;
  final navigator = Navigator.of(context, rootNavigator: true);

  final confirmed = await showDeleteWarningSheet(context);

  if (!confirmed || !context.mounted) return;

  final deleted = await showDeleteAccountSheet(
    context,
    onDelete: (password) async {
      final failure = await auth.deleteAccount(
        password: password,
        beforeDelete: () async {
          await appState.stopAndSaveAllActiveSessions();
          await appState.waitForPendingReflections();
          await syncService.pushNow();
        },
      );
      // cleared here, the sign out closes the sheet before it can report back
      if (failure == null && uid != null) await upcoming.clear(uid);
      return failure;
    },
  );
  if (!deleted) return;

  navigator.pushNamedAndRemoveUntil('/', (route) => false);
}
