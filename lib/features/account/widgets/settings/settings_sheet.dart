import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/events/events.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/features/muto/muto.dart';

import 'alerts_step.dart';
import 'delete_steps.dart';
import 'look_steps.dart';
import 'profile_step.dart';
import 'settings_step.dart';
import 'streak_levels_step.dart';
import 'support_step.dart';
import 'tabs_step.dart';
import 'touch_step.dart';

Future<void> showSettingsSheet(
  BuildContext context, {
  required SettingsStep step,
  required String uid,
}) => showNumerFormSheet<void>(
  context,
  builder: (_) => SettingsSheet(step: step, uid: uid),
);

// what a row of the settings opens, its steps take each other's place
class SettingsSheet extends StatefulWidget {
  const SettingsSheet({super.key, required this.step, required this.uid});

  final SettingsStep step;
  final String uid;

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

  Future<DeleteAccountFailure?> _delete([String? password]) async {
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
    return NumerSheetStepsScope(
      onBack: _steps.length > 1 ? _back : null,
      isBusy: _isLeaving,
      child: NumerSheetFrame(
        child: NumerStepMorph(
          child: KeyedSubtree(key: ValueKey(step), child: _body(step)),
        ),
      ),
    );
  }

  Widget _body(SettingsStep step) => switch (step) {
    SettingsStep.profile => ProfileStep(
      onSaved: () => Navigator.of(context).pop(),
    ),
    SettingsStep.streak => const StreakLevelsStep(),
    SettingsStep.look => const LookStep(),
    SettingsStep.tabs => const TabsStep(),
    SettingsStep.marketplace => MarketplaceStep(
      uid: widget.uid,
      onSaved: () => Navigator.of(context).pop(),
    ),
    SettingsStep.telegram => TelegramStep(uid: widget.uid),
    SettingsStep.language => const LanguageStep(),
    SettingsStep.week => const WeekStartStep(),
    SettingsStep.progress => const ProgressStep(),
    SettingsStep.touch => const TouchStep(),
    SettingsStep.alerts => AlertsStep(uid: widget.uid),
    SettingsStep.export => const ExportForm(),
    SettingsStep.support => const SupportStep(),
    SettingsStep.delete => DeleteWarningStep(
      onHeld: () => _go(SettingsStep.phrase),
    ),
    SettingsStep.phrase => DeletePhraseStep(
      onBack: _back,
      onTyped: () async {
        if (!context.read<AuthController>().deletesWithPassword) {
          return _delete();
        }
        _go(SettingsStep.password);
        return null;
      },
    ),
    SettingsStep.password => DeletePasswordStep(
      onBack: _back,
      onDelete: _delete,
    ),
  };
}
