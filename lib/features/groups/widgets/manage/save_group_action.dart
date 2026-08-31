import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'group_draft.dart';

const _size = 48.0;

// a check that is only there while something can be saved
class SaveGroupAction extends StatelessWidget {
  const SaveGroupAction({super.key, required this.draft, required this.onSave});

  final GroupDraft draft;

  // null while the group is going away
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) => SizedBox.square(
      dimension: _size,
      child: AnimatedSwitcher(
        duration: NumerMotion.of(context, NumerMotion.slow),
        transitionBuilder: (child, shown) => FadeTransition(
          opacity: shown,
          child: ScaleTransition(scale: shown, child: child),
        ),
        child: _content(context),
      ),
    ),
  );

  Widget _content(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (draft.isSaving) {
      return Center(
        child: NumerButtonChild(
          label: '',
          loading: true,
          loadingHint: '${l10n.saveChanges}, ${l10n.loadingHint}',
        ),
      );
    }
    if (!draft.isChanged || draft.isNameMissing) return const SizedBox.shrink();
    return NumerIconAction(
      tooltip: l10n.saveChanges,
      onPressed: onSave,
      icon: Icon(
        Icons.check_rounded,
        size: 28,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
