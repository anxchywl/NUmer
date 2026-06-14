import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

Future<bool> showDeletePhraseSheet(BuildContext context) async {
  final typed = await showNumerFormSheet<bool>(
    context,
    builder: (_) => const _PhraseSheet(),
  );
  return typed ?? false;
}

class _PhraseSheet extends StatefulWidget {
  const _PhraseSheet();

  @override
  State<_PhraseSheet> createState() => _PhraseSheetState();
}

class _PhraseSheetState extends State<_PhraseSheet> {
  final _controller = TextEditingController();
  final _focus = NumerSheetFocusMode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool _matches(AppLocalizations l10n) =>
      _controller.text.trim() == l10n.deleteAccountPhrase;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return NumerSheetBody(
      title: l10n.deleteAccountFinalTitle,
      focusMode: _focus,
      builder: (context) => _content(context, l10n),
      primaryAction: _actions(context, l10n),
    );
  }

  // the phrase to copy stays on screen while typing
  Widget _content(BuildContext context, AppLocalizations l10n) {
    final error = Theme.of(context).colorScheme.error;
    final mismatch = _controller.text.isNotEmpty && !_matches(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.deleteAccountTypePrompt, style: context.text.body),
        const SizedBox(height: NumerSpace.sm),
        SelectableText(
          l10n.deleteAccountPhrase,
          style: context.text.rowTitle.copyWith(color: error),
        ),
        const SizedBox(height: NumerSpace.lg),
        TextField(
          controller: _controller,
          focusNode: _focus.nodeFor('phrase'),
          autofocus: true,
          decoration: InputDecoration(
            hintText: l10n.deleteAccountPhraseHint,
            errorText: mismatch ? l10n.deleteAccountPhraseMismatch : null,
          ),
        ),
      ],
    );
  }

  Widget _actions(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: _matches(l10n) ? () => Navigator.pop(context, true) : null,
          child: Text(l10n.deleteAccountForever),
        ),
        _cancel(l10n),
      ],
    );
  }

  Widget _cancel(AppLocalizations l10n) {
    return ListenableBuilder(
      listenable: _focus,
      builder: (context, _) {
        // the keyboard arriving changes no focus, so the insets rebuild this too
        MediaQuery.viewInsetsOf(context);
        return NumerFocusFold(
          hidden: _focus.hidesChrome,
          child: Padding(
            padding: const EdgeInsets.only(top: NumerSpace.sm),
            child: TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
          ),
        );
      },
    );
  }
}
