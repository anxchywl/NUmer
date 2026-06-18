import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

import '../universal_avatar.dart';

const double _avatarSize = 40;

class SettingsIdentityCard extends StatelessWidget {
  const SettingsIdentityCard({super.key, required this.onSignOut});

  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final auth = context.watch<AuthController>();
    final user = auth.currentUser;
    final profile = auth.profile;
    final displayName =
        (state.profileName != null && state.profileName!.trim().isNotEmpty)
        ? state.profileName!.trim()
        : (((profile?['displayName'] as String?) ??
                  user?.displayName ??
                  'Unknown user')
              .trim());
    final loginLabel =
        (profile?['login'] as String?) ?? user?.email ?? 'Unknown login';

    return Padding(
      padding: const EdgeInsets.only(bottom: NumerSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NumerBlock(
            children: [
              NumerRow(
                leading: UniversalAvatar(
                  name: displayName,
                  avatarIndex: state.profileAvatarIndex,
                  avatarColorValue: state.profileAvatarColorValue,
                  avatarImageBytes: state.profileAvatarImage,
                  size: _avatarSize,
                ),
                title: displayName,
                subtitle: loginLabel,
              ),
            ],
          ),
          const SizedBox(height: NumerSpace.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                _signOutButton(context, auth.isBusy),
                _syncButton(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _signOutButton(BuildContext context, bool isBusy) {
    return TextButton.icon(
      onPressed: isBusy ? null : onSignOut,
      icon: const Icon(Icons.logout),
      label: Text(AppLocalizations.of(context)!.signOut),
    );
  }

  Widget _syncButton(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final syncing = context.watch<SyncService>().status == SyncStatus.syncing;
    return TextButton(
      onPressed: syncing
          ? null
          : () => context.read<SyncService>().syncNow(full: true),
      child: NumerButtonChild(
        label: l10n.syncNow,
        icon: const Icon(Icons.sync),
        loading: syncing,
        loadingHint: l10n.syncing,
      ),
    );
  }
}
