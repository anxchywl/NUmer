import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'settings_delete_confirm.dart';

Future<bool> showDeleteWarningSheet(BuildContext context) async {
  final confirmed = await showNumerSheet<bool>(
    context,
    title: AppLocalizations.of(context)!.deleteAccount,
    builder: (_) => const _WarningText(),
    primaryAction: const _WarningActions(),
  );
  return confirmed ?? false;
}

class _WarningText extends StatelessWidget {
  const _WarningText();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = context.text.body;
    final removed = [
      l10n.deleteAccountRemovesStudy,
      l10n.deleteAccountRemovesGroups,
      l10n.deleteAccountRemovesProfile,
      l10n.deleteAccountRemovesModules,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.deleteAccountPermanent,
          style: body.copyWith(color: Theme.of(context).colorScheme.error),
        ),
        const SizedBox(height: NumerSpace.md),
        Text(l10n.deleteAccountRemovesIntro, style: body),
        for (final line in removed)
          Padding(
            padding: const EdgeInsets.only(
              left: NumerSpace.md,
              top: NumerSpace.sm,
            ),
            child: Text(line, style: body),
          ),
        const SizedBox(height: NumerSpace.md),
        Text(l10n.deleteAccountHoldConfirmDetail, style: body),
      ],
    );
  }
}

class _WarningActions extends StatelessWidget {
  const _WarningActions();

  // the hold only opens the second step, which asks for a typed phrase
  Future<void> _askForPhrase(BuildContext context) async {
    final typed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const DeleteAccountTextConfirmDialog(),
    );
    if (typed == true && context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HoldToConfirmButton(
          label: l10n.delete,
          holdDuration: const Duration(seconds: 5),
          backgroundColor: scheme.errorContainer,
          fillColor: scheme.error,
          textColor: scheme.error,
          onConfirmed: () => _askForPhrase(context),
        ),
        const SizedBox(height: NumerSpace.sm),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
