import 'package:flutter/material.dart';
import 'package:muto_feature/muto_feature.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const _rowHeight = 52.0;

// the room of both fields
const _failedHeight = 132.0;

class MarketplaceContactsStep extends StatelessWidget {
  const MarketplaceContactsStep({
    super.key,
    required this.draft,
    required this.focus,
    required this.failure,
    required this.isSaving,
    required this.onRetry,
    required this.onSave,
    required this.onBlocked,
    required this.onRules,
  });

  // null until the contacts have arrived
  final ContactsDraft? draft;
  final NumerSheetFocusMode focus;
  final MutoFailure? failure;
  final bool isSaving;
  final VoidCallback onRetry;
  final VoidCallback onSave;
  final VoidCallback onBlocked;
  final VoidCallback onRules;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return NumerFocusForm(
      focus: focus,
      doneLabel: l10n.focusDone,
      bar: Padding(
        padding: const EdgeInsets.only(bottom: NumerSpace.md),
        child: _bar(l10n),
      ),
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NumerStepMorph(
            hasSize: false,
            child: KeyedSubtree(
              key: ValueKey((draft == null, failure == null)),
              child: _contacts(context, l10n),
            ),
          ),
          NumerFocusFold(
            hidden: focus.hidesChrome,
            animateSize: false,
            child: Column(
              children: [
                _LinkRow(title: l10n.mutoBlockedSellers, onTap: onBlocked),
                _LinkRow(title: l10n.communityRulesTitle, onTap: onRules),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(AppLocalizations l10n) {
    final draft = this.draft;
    return ListenableBuilder(
      listenable: Listenable.merge([draft]),
      builder: (context, _) => NumerSheetBar(
        title: l10n.moduleMutoTitle,
        hasBack: false,
        actions: [
          NumerSheetBarAction(
            icon: Icons.check_rounded,
            tooltip: l10n.save,
            isShown: draft?.canSave ?? false,
            isLoading: isSaving,
            loadingHint: l10n.loadingHint,
            onPressed: (draft?.canSave ?? false) ? onSave : null,
          ),
        ],
      ),
    );
  }

  Widget _contacts(BuildContext context, AppLocalizations l10n) {
    final draft = this.draft;
    final failure = this.failure;
    if (draft == null) {
      if (failure == null) return const ContactFieldsSkeleton();
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _failedHeight),
        child: NumerErrorState(
          message: failure is NetworkFailure
              ? l10n.codeOffline
              : l10n.mutoContactsLoadFailed,
          retryLabel: l10n.retry,
          onRetry: onRetry,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContactFields(draft: draft, focus: focus, isEnabled: !isSaving),
        if (failure != null)
          NumerFocusFold(
            hidden: focus.hidesChrome,
            animateSize: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: NumerSpace.sm),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  failure is NetworkFailure
                      ? l10n.codeOffline
                      : l10n.mutoContactsSaveFailed,
                  style: context.text.label.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NumerPressable(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _rowHeight),
      child: Row(
        children: [
          Expanded(child: Text(title, style: context.text.item)),
          Icon(
            Icons.chevron_right_rounded,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    ),
  );
}
