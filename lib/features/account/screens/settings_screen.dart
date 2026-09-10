import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../data/sign_out.dart';
import '../widgets/settings/look_steps.dart';
import '../widgets/settings/more_panel.dart';
import '../widgets/settings/settings_identity.dart';
import '../widgets/settings/settings_sheet.dart';
import '../widgets/settings/settings_step.dart';

const _maxTitleScale = 1.3;

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  PackageInfo? _info;

  // the account is on its way out, nothing else can be opened
  bool _isLeaving = false;

  @override
  void initState() {
    super.initState();
    _loadInfo();
  }

  Future<void> _loadInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) setState(() => _info = info);
  }

  Future<void> _signOut() async {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    final isSure = await showNumerConfirm(
      context,
      title: l10n.signOutTitle,
      body: l10n.signOutBody,
      confirmLabel: l10n.signOut,
    );
    if (!isSure || !mounted) return;
    setState(() => _isLeaving = true);
    try {
      await signOutAndReset(context);
      navigator.popUntil((route) => route.isFirst);
    } finally {
      if (mounted) setState(() => _isLeaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final uid = context.watch<AuthController>().currentUser?.uid;
    return PopScope(
      canPop: !_isLeaving,
      child: Scaffold(
        body: AbsorbPointer(
          absorbing: _isLeaving,
          child: CustomScrollView(
            slivers: [
              // scrolls away with the page
              SliverAppBar(
                titleSpacing: 0,
                title: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: _maxTitleScale,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l10n.settingsTitle,
                      style: context.text.pageTitle,
                    ),
                  ),
                ),
                actions: [
                  if (uid != null)
                    IconButton(
                      tooltip: l10n.signOut,
                      onPressed: _isLeaving ? null : _signOut,
                      icon: const Icon(Icons.logout_rounded),
                    ),
                  const SizedBox(width: NumerSpace.sm),
                ],
              ),
              if (uid == null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text(l10n.pleaseSignInToViewAccount)),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    NumerSpace.lg,
                    NumerSpace.lg,
                    NumerSpace.lg,
                    MediaQuery.paddingOf(context).bottom + NumerSpace.xl,
                  ),
                  sliver: SliverList.list(children: _content(l10n, uid)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(AppLocalizations l10n, String uid) {
    final isReady =
        context.watch<AuthController>().isProfileReady &&
        context.watch<AppState>().isLoaded;
    void open(SettingsStep step) =>
        showSettingsSheet(context, step: step, uid: uid);
    return [
      SettingsIdentity(
        // what is not here yet would be saved as empty
        onTap: isReady ? () => open(SettingsStep.profile) : null,
      ),
      const SizedBox(height: NumerSpace.xl),
      LookPanel(uid: uid, onOpen: open),
      const SizedBox(height: NumerSpace.md),
      MorePanel(onExport: () => open(SettingsStep.export)),
      const SizedBox(height: NumerSpace.lg),
      Center(
        child: TextButton(
          style: NumerTheme.destructive(Theme.of(context).colorScheme).copyWith(
            // words alone, the filled one comes with the question
            backgroundBuilder: (_, _, child) => child!,
          ),
          onPressed: _isLeaving ? null : () => open(SettingsStep.delete),
          child: Text(l10n.deleteAccount),
        ),
      ),
      const SizedBox(height: NumerSpace.sm),
      if (_info case final info?)
        Text(
          '${l10n.appVersion} ${info.version} (${info.buildNumber})',
          textAlign: TextAlign.center,
          style: context.text.label,
        ),
    ];
  }
}
