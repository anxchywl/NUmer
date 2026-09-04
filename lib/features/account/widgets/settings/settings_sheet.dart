import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/sheet_frame.dart';
import 'package:numer_app/shared/widgets/sheet_morph.dart';
import 'package:numer_app/shared/widgets/sheet_steps_scope.dart';

import '../../data/sign_out.dart';
import 'about_step.dart';
import 'alerts_step.dart';
import 'data_step.dart';
import 'delete_steps.dart';
import 'look_steps.dart';
import 'profile_step.dart';
import 'settings_step.dart';

Future<void> showSettingsSheet(
  BuildContext context, {
  required SettingsStep step,
  required String uid,
  PackageInfo? info,
}) => showNumerFormSheet<void>(
  context,
  builder: (_) => SettingsSheet(step: step, uid: uid, info: info),
);

// what a row of the settings opens, its steps take each other's place
class SettingsSheet extends StatefulWidget {
  const SettingsSheet({
    super.key,
    required this.step,
    required this.uid,
    this.info,
  });

  final SettingsStep step;
  final String uid;
  final PackageInfo? info;

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  late final _steps = [widget.step];

  // the account is on its way out, nothing closes the sheet
  bool _isLeaving = false;

  void _go(SettingsStep step) => setState(() => _steps.add(step));

  void _back() => setState(() {
    if (_steps.length > 1) _steps.removeLast();
  });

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

  Future<DeleteAccountFailure?> _delete(String password) async {
    final navigator = Navigator.of(context);
    final auth = context.read<AuthController>();
    final state = context.read<AppState>();
    final sync = context.read<SyncService>();
    final upcoming = context.read<UpcomingStore>();
    setState(() => _isLeaving = true);
    DeleteAccountFailure? failure;
    try {
      failure = await auth.deleteAccount(
        password: password,
        beforeDelete: () async {
          await state.stopAndSaveAllActiveSessions();
          await sync.pushNow();
        },
      );
    } finally {
      if (mounted) setState(() => _isLeaving = false);
    }
    if (failure != null) return failure;
    // the sign out may already have closed this sheet along with every screen
    await upcoming.clear(widget.uid);
    navigator.pushNamedAndRemoveUntil('/', (route) => false);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps.last;
    return SheetStepsScope(
      onBack: _steps.length > 1 ? _back : null,
      isBusy: _isLeaving,
      child: SheetFrame(
        child: SheetMorph(
          child: KeyedSubtree(key: ValueKey(step), child: _body(step)),
        ),
      ),
    );
  }

  Widget _body(SettingsStep step) => switch (step) {
    SettingsStep.profile => ProfileStep(
      onSaved: () => Navigator.of(context).pop(),
    ),
    SettingsStep.look => LookStep(onOpen: _go),
    SettingsStep.language => LanguageStep(onBack: _back),
    SettingsStep.week => WeekStartStep(onBack: _back),
    SettingsStep.progress => ProgressStep(onBack: _back),
    SettingsStep.alerts => AlertsStep(uid: widget.uid),
    SettingsStep.data => DataStep(
      isSigningOut: _isLeaving,
      onExport: () => _go(SettingsStep.export),
      onSignOut: _signOut,
      onDelete: () => _go(SettingsStep.delete),
    ),
    SettingsStep.export => ExportForm(onBack: _back),
    SettingsStep.delete => DeleteWarningStep(
      onBack: _back,
      onHeld: () => _go(SettingsStep.phrase),
    ),
    SettingsStep.phrase => DeletePhraseStep(
      onBack: _back,
      onTyped: () => _go(SettingsStep.password),
    ),
    SettingsStep.password => DeletePasswordStep(
      onBack: _back,
      onDelete: _delete,
    ),
    SettingsStep.about => AboutStep(info: widget.info),
  };
}
