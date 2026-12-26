import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'settings_hold_button.dart';
import 'settings_step.dart';

class DeleteWarningStep extends StatelessWidget {
  const DeleteWarningStep({super.key, required this.onHeld});

  // the hold only opens the next step, which asks for a typed phrase
  final VoidCallback onHeld;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SettingsStepBody(
      title: l10n.deleteAccountTitle,
      children: [
        Text(
          l10n.deleteAccountBody,
          textAlign: TextAlign.center,
          style: context.text.item,
        ),
        const SizedBox(height: NumerSpace.xl),
        HoldToConfirmButton(
          label: l10n.deleteAccountHold,
          onConfirmed: () async {
            onHeld();
            return true;
          },
        ),
      ],
    );
  }
}

class DeletePhraseStep extends StatefulWidget {
  const DeletePhraseStep({
    super.key,
    required this.onBack,
    required this.onTyped,
  });

  final VoidCallback onBack;
  // deletes at once or opens the step that asks for the password
  final Future<DeleteAccountFailure?> Function() onTyped;

  @override
  State<DeletePhraseStep> createState() => _DeletePhraseStepState();
}

class _DeletePhraseStepState extends State<DeletePhraseStep> {
  final _phrase = TextEditingController();
  final _focus = NumerSheetFocusMode();
  bool _isDeleting = false;
  DeleteAccountFailure? _failure;

  @override
  void dispose() {
    _phrase.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    _focus.release();
    setState(() {
      _isDeleting = true;
      _failure = null;
    });
    final failure = await widget.onTyped();
    if (failure == null || !mounted) return;
    setState(() {
      _isDeleting = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typed = _phrase.text.trim();
    final matches = typed == l10n.deleteAccountPhrase;
    return _OneField(
      title: l10n.deleteAccountFinalTitle,
      focus: _focus,
      onBack: _isDeleting ? null : widget.onBack,
      // the phrase to copy stays on screen while typing
      children: [
        Text(
          l10n.deleteAccountPhrase,
          textAlign: TextAlign.center,
          style: context.text.itemStrong,
        ),
        const SizedBox(height: NumerSpace.lg),
        TextField(
          controller: _phrase,
          focusNode: _focus.nodeFor('phrase'),
          enabled: !_isDeleting,
          onChanged: (_) => setState(() {}),
          style: context.text.heading.copyWith(fontWeight: FontWeight.w400),
          decoration: numerFieldDecoration(
            context,
            isOnSheet: true,
            hint: l10n.deleteAccountPhraseHint,
            error: typed.isEmpty || matches
                ? _errorText(l10n, _failure)
                : l10n.deleteAccountPhraseMismatch,
          ),
        ),
        const SizedBox(height: NumerSpace.lg),
        FilledButton(
          style: NumerTheme.destructive(Theme.of(context).colorScheme),
          onPressed: matches && !_isDeleting ? _submit : null,
          child: NumerButtonChild(
            label: l10n.deleteAccountContinue,
            loading: _isDeleting,
            loadingHint: l10n.loadingHint,
          ),
        ),
      ],
    );
  }
}

String? _errorText(AppLocalizations l10n, DeleteAccountFailure? failure) =>
    switch (failure) {
      null || DeleteAccountFailure.cancelled => null,
      DeleteAccountFailure.wrongPassword => l10n.deleteAccountWrongPassword,
      DeleteAccountFailure.otherAccount => l10n.deleteAccountOtherAccount,
      DeleteAccountFailure.network => l10n.deleteAccountNetworkError,
      DeleteAccountFailure.failed => l10n.deleteAccountFailed,
    };

typedef DeleteAccountAction =
    Future<DeleteAccountFailure?> Function(String password);

class DeletePasswordStep extends StatefulWidget {
  const DeletePasswordStep({
    super.key,
    required this.onBack,
    required this.onDelete,
  });

  final VoidCallback onBack;
  final DeleteAccountAction onDelete;

  @override
  State<DeletePasswordStep> createState() => _DeletePasswordStepState();
}

class _DeletePasswordStepState extends State<DeletePasswordStep> {
  final _password = TextEditingController();
  final _focus = NumerSheetFocusMode();
  bool _isDeleting = false;
  DeleteAccountFailure? _failure;

  @override
  void dispose() {
    _password.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isDeleting || _password.text.isEmpty) return;
    setState(() {
      _isDeleting = true;
      _failure = null;
    });
    final failure = await widget.onDelete(_password.text);
    // after a deletion every screen goes, nothing is left to show
    if (failure == null || !mounted) return;
    setState(() {
      _isDeleting = false;
      _failure = failure;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _OneField(
      title: l10n.deleteAccountPassword,
      focus: _focus,
      onBack: _isDeleting ? null : widget.onBack,
      children: [
        TextField(
          controller: _password,
          focusNode: _focus.nodeFor('password'),
          obscureText: true,
          enabled: !_isDeleting,
          autofillHints: const [AutofillHints.password],
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
          style: context.text.heading.copyWith(fontWeight: FontWeight.w400),
          decoration: numerFieldDecoration(
            context,
            isOnSheet: true,
            hint: l10n.password,
            error: _errorText(l10n, _failure),
          ),
        ),
        const SizedBox(height: NumerSpace.lg),
        FilledButton(
          style: NumerTheme.destructive(Theme.of(context).colorScheme),
          onPressed: _isDeleting || _password.text.isEmpty ? null : _submit,
          child: NumerButtonChild(
            label: l10n.deleteAccountForever,
            loading: _isDeleting,
            loadingHint: l10n.loadingHint,
          ),
        ),
      ],
    );
  }
}

// one field and the button that sends it, the title leaves while it is typed in
class _OneField extends StatelessWidget {
  const _OneField({
    required this.title,
    required this.focus,
    required this.onBack,
    required this.children,
  });

  final String title;
  final NumerSheetFocusMode focus;
  final VoidCallback? onBack;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    focus.setKeyboardVisible(MediaQuery.viewInsetsOf(context).bottom > 0);
    return ListenableBuilder(
      listenable: focus,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // the sheet around it animates the height
          NumerFocusFold(
            hidden: focus.hidesChrome,
            animateSize: false,
            child: Padding(
              padding: const EdgeInsets.only(bottom: NumerSpace.md),
              child: NumerSheetBar(title: title, onBack: onBack),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}
