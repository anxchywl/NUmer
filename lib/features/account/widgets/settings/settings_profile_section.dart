import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

import '../profile_form.dart';

class SettingsProfileSection extends StatelessWidget {
  const SettingsProfileSection({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final auth = context.watch<AuthController>();
    final l10n = AppLocalizations.of(context)!;
    return NumerSection(
      title: l10n.profile,
      child: auth.isProfileReady && state.isLoaded
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
              child: _form(context, state, auth),
            )
          : const NumerSkeleton(),
    );
  }

  Widget _form(BuildContext context, AppState state, AuthController auth) {
    return ProfileForm(
      // the identity row above already shows the avatar and name
      showPreview: false,
      initialName: state.profileName ?? '',
      initialMajor: state.major,
      initialContact: state.profileContact,
      initialGoal: state.profileGoal,
      initialAvatarIndex: state.profileAvatarIndex,
      initialAvatarColorValue: state.profileAvatarColorValue,
      initialAvatarBytes: state.profileAvatarImage,
      primaryButtonLabel: AppLocalizations.of(context)!.save,
      onSubmit: (data) async {
        final appState = context.read<AppState>();
        auth.updateDisplayName(data.name);
        await appState.saveProfile(
          name: data.name,
          goal: data.goal,
          majorText: data.major,
          contact: data.contact,
          avatarIndex: data.avatarIndex,
          avatarColorValue: data.avatarColorValue,
        );
      },
    );
  }
}
