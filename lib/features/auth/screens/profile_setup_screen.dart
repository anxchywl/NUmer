import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/auth/data/auth_service.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _focus = NumerSheetFocusMode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    final l10n = AppLocalizations.of(context)!;
    final isSure = await showNumerConfirm(
      context,
      title: l10n.signOutTitle,
      body: l10n.signOutBody,
      confirmLabel: l10n.signOut,
    );
    if (isSure && mounted) widget.onSignOut();
  }

  Future<void> _save(ProfileFormData data) async {
    final auth = context.read<AuthController>();
    if (auth.currentUser == null) return;
    await context.read<AppState>().saveProfile(
      name: data.name,
      goal: data.goal,
      majorText: data.major,
      contact: data.contact,
      avatarIndex: data.avatarIndex,
      avatarColorValue: data.avatarColorValue,
    );
    auth.applyLocalProfile(data.name);
  }

  @override
  Widget build(BuildContext context) =>
      SheetFocusBuilder(focus: _focus, builder: _page);

  Widget _page(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return NumerScrollPage(
      title: NumerFittedTitle(l10n.completeProfileTitle),
      actions: [
        IconButton(
          tooltip: l10n.signOut,
          onPressed: _signOut,
          icon: const Icon(Icons.logout_rounded),
        ),
      ],
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            NumerSpace.lg,
            NumerSpace.lg,
            NumerSpace.lg,
            MediaQuery.paddingOf(context).bottom + NumerSpace.xl,
          ),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Card(
                  margin: EdgeInsets.zero,
                  color: Theme.of(context).colorScheme.surfaceContainerHigh,
                  child: Padding(
                    padding: const EdgeInsets.all(NumerSpace.xl),
                    child: _form(l10n),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _form(AppLocalizations l10n) {
    final auth = context.watch<AuthController>();
    final profile = auth.profile;
    final name =
        (profile?['profileName'] as String?) ??
        (profile?['displayName'] as String?) ??
        auth.currentUser?.displayName ??
        '';
    return ProfileForm(
      focusMode: _focus,
      initialName: name,
      initialMajor: profile?['major'] as String?,
      initialContact: profile?['profileContact'] as String?,
      initialGoal: profile?['profileGoal'] as String?,
      hasGoal: false,
      // the keyboard would hide the character of a name that is already there
      autofocusName: name.trim().isEmpty,
      primaryButtonLabel: l10n.completeSetupButton,
      onSubmit: _save,
    );
  }
}
