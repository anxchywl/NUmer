import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/auth/data/auth_service.dart';
import 'package:numer_app/features/terms/terms.dart';
import 'package:numer_app/l10n/app_localizations.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  bool _asksTerms = false;
  bool _hasTerms = false;
  bool _hasPrivacy = false;

  @override
  void initState() {
    super.initState();
    // read once, saving the answer must not take the rows away mid-way
    final auth = context.read<AuthController>();
    final uid = auth.currentUser?.uid;
    _asksTerms = uid == null || !hasAcceptedTerms(uid, auth.profile);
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

  Future<void> _save(ProfileSetupData data) async {
    final auth = context.read<AuthController>();
    final uid = auth.currentUser?.uid;
    if (uid == null) return;
    final state = context.read<AppState>();
    if (_asksTerms) await acceptCurrentTerms(uid);
    await state.saveProfile(
      name: data.name,
      goal: auth.profile?['profileGoal'] as String?,
      majorText: data.major,
      contact: data.contact,
      avatarIndex: data.avatarIndex,
    );
    auth.applyLocalProfile(data.name);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final profile = auth.profile;
    return ProfileSetupSteps(
      name:
          (profile?['profileName'] as String?) ??
          (profile?['displayName'] as String?) ??
          auth.currentUser?.displayName ??
          '',
      major: profile?['major'] as String?,
      contact: profile?['profileContact'] as String?,
      checks: _asksTerms ? _checks() : null,
      canFinish: !_asksTerms || (_hasTerms && _hasPrivacy),
      onFinish: _save,
      onSignOut: _signOut,
    );
  }

  Widget _checks() => TermsChecks(
    hasTerms: _hasTerms,
    hasPrivacy: _hasPrivacy,
    onTerms: (isOn) => setState(() => _hasTerms = isOn),
    onPrivacy: (isOn) => setState(() => _hasPrivacy = isOn),
  );
}
