import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';

import '../data/auth_service.dart';
import 'auth_draft.dart';
import 'auth_error_text.dart';
import 'auth_field.dart';
import 'register_fields.dart';

// one question a page, the account is made in one call after the last
class RegisterForm extends StatefulWidget {
  const RegisterForm({
    super.key,
    required this.draft,
    required this.isBusy,
    required this.focus,
    required this.step,
    required this.onStep,
    required this.onBack,
  });

  final AuthDraft draft;
  final bool isBusy;
  final NumerSheetFocusMode focus;
  final RegisterStep step;
  final ValueChanged<RegisterStep> onStep;
  final VoidCallback onBack;

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _keys = [
    for (final _ in RegisterStep.values) GlobalKey<FormFieldState<String>>(),
  ];
  final _checked = <RegisterStep>{};

  bool get _isLast => widget.step == RegisterStep.password;

  @override
  Widget build(BuildContext context) {
    final isTyping = widget.focus.hidesChrome;
    return AutofillGroup(
      child: Column(
        mainAxisAlignment: isTyping
            ? MainAxisAlignment.center
            : MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NumerFocusFold(hidden: isTyping, child: _backButton(context)),
          _question(context),
          SheetDoneActions(focus: widget.focus, actions: _actions(context)),
        ],
      ),
    );
  }

  Widget _backButton(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      color: Theme.of(context).colorScheme.primary,
      onPressed: widget.isBusy ? null : widget.onBack,
      icon: const Icon(Icons.arrow_back_rounded),
    ),
  );

  Widget _question(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = switch (widget.step) {
      RegisterStep.name => l10n.authNameStep,
      RegisterStep.email => l10n.authEmailStep,
      RegisterStep.password => l10n.authPasswordStep,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumerFocusFold(
          hidden: widget.focus.hidesChrome,
          child: Padding(
            padding: const EdgeInsets.only(bottom: NumerSpace.xl),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: context.text.screenTitle,
            ),
          ),
        ),
        // all three stay in the tree, so a password manager saves them together
        for (final step in RegisterStep.values)
          Offstage(
            offstage: step != widget.step,
            child: AuthFieldFold(
              focus: widget.focus,
              id: registerFieldId(step),
              child: RegisterField(
                step: step,
                fieldKey: _keys[step.index],
                draft: widget.draft,
                focus: widget.focus,
                isChecked: _checked.contains(step),
                onSubmitted: _fromKeyboard,
              ),
            ),
          ),
        if (widget.focus.isTyping) const SizedBox(height: NumerSpace.lg),
      ],
    );
  }

  Widget _actions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: NumerSpace.lg),
        FilledButton(
          onPressed: widget.isBusy ? null : _advance,
          child: NumerButtonChild(
            label: _isLast ? l10n.createAccount : l10n.authNext,
            loading: widget.isBusy,
            loadingHint: l10n.loadingHint,
          ),
        ),
        if (_isLast) ...[
          const SizedBox(height: NumerSpace.md),
          Text(
            l10n.afterCreatingAccount,
            textAlign: TextAlign.center,
            style: context.text.meta,
          ),
        ],
      ],
    );
  }

  bool _isValid(RegisterStep step) {
    final isValid = _keys[step.index].currentState!.validate();
    if (!isValid) setState(() => _checked.add(step));
    return isValid;
  }

  // the keyboard stays up and follows to the next question
  void _fromKeyboard() {
    if (!_isValid(widget.step)) return;
    if (_isLast) {
      _submit();
      return;
    }
    final next = RegisterStep.values[widget.step.index + 1];
    widget.onStep(next);
    widget.focus.moveTo(registerFieldId(next));
  }

  void _advance() {
    widget.focus.release();
    if (!_isValid(widget.step)) return;
    if (_isLast) {
      _submit();
      return;
    }
    widget.onStep(RegisterStep.values[widget.step.index + 1]);
  }

  Future<void> _submit() async {
    if (widget.isBusy) return;
    widget.focus.release();
    // a password manager can have rewritten an earlier answer
    for (final step in RegisterStep.values) {
      if (!_isValid(step)) {
        widget.onStep(step);
        return;
      }
    }

    final auth = context.read<AuthController>();
    final error = await auth.register(
      email: widget.draft.email.text.trim().toLowerCase(),
      displayName: widget.draft.name.text.trim(),
      password: widget.draft.password.text,
    );

    if (!mounted) return;

    if (error != null) showAuthError(context, error);
  }
}
