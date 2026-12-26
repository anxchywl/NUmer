import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';

import '../data/auth_service.dart';
import '../screens/reset_password_sheet.dart';
import 'auth_brand.dart';
import 'auth_draft.dart';
import 'auth_error_text.dart';
import 'auth_field.dart';
import 'auth_validators.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({
    super.key,
    required this.draft,
    required this.isBusy,
    required this.focus,
    required this.onCreateAccount,
  });

  final AuthDraft draft;
  final bool isBusy;
  final NumerSheetFocusMode focus;
  final VoidCallback onCreateAccount;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _autoValidate = false;

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(
      child: Form(
        key: _formKey,
        autovalidateMode: _autoValidate
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          mainAxisAlignment: widget.focus.hidesChrome
              ? MainAxisAlignment.end
              : MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox.shrink(),
            NumerFocusFold(
              hidden: widget.focus.hidesChrome,
              child: const AuthBrand(),
            ),
            _fields(context),
          ],
        ),
      ),
    );
  }

  Widget _fields(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AuthFieldFold(
        focus: widget.focus,
        id: 'loginEmail',
        child: TextFormField(
          focusNode: widget.focus.nodeFor('loginEmail'),
          controller: widget.draft.loginEmail,
          textInputAction: TextInputAction.next,
          keyboardType: TextInputType.emailAddress,
          textAlignVertical: TextAlignVertical.center,
          autofillHints: const [AutofillHints.email],
          inputFormatters: emailInputFormatters,
          decoration: authFieldDecoration(
            context,
            label: AppLocalizations.of(context)!.emailAddress,
          ),
          validator: (value) {
            final trimmed = value?.trim() ?? '';
            if (trimmed.isEmpty) {
              return AppLocalizations.of(context)!.enterEmail;
            }
            if (!emailRegex.hasMatch(trimmed.toLowerCase())) {
              return AppLocalizations.of(context)!.invalidEmail;
            }
            return null;
          },
          onFieldSubmitted: (_) => widget.focus.moveTo('loginPassword'),
        ),
      ),
      NumerFocusGap(hidden: widget.focus.hidesChrome),
      AuthFieldFold(
        focus: widget.focus,
        id: 'loginPassword',
        child: TextFormField(
          focusNode: widget.focus.nodeFor('loginPassword'),
          controller: widget.draft.loginPassword,
          autofillHints: const [AutofillHints.password],
          obscureText: _obscurePassword,
          textAlignVertical: TextAlignVertical.center,
          inputFormatters: passwordInputFormatters,
          decoration: authFieldDecoration(
            context,
            label: AppLocalizations.of(context)!.password,
            suffix: IconButton(
              tooltip: _obscurePassword
                  ? AppLocalizations.of(context)!.showPassword
                  : AppLocalizations.of(context)!.hidePassword,
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
          onFieldSubmitted: (_) => _submit(),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return AppLocalizations.of(context)!.enterPassword;
            }
            if (hasInvalidPasswordChars(value)) {
              return AppLocalizations.of(context)!.passwordInvalidChars;
            }
            return null;
          },
        ),
      ),
      if (widget.focus.isTyping) const SizedBox(height: NumerSpace.lg),
      SheetDoneActions(focus: widget.focus, actions: _actions(context)),
    ],
  );

  Widget _actions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = Theme.of(context).colorScheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: NumerSpace.lg),
        FilledButton(
          onPressed: widget.isBusy ? null : _submit,
          child: NumerButtonChild(
            label: l10n.signIn,
            loading: widget.isBusy,
            loadingHint: l10n.loadingHint,
          ),
        ),
        const SizedBox(height: NumerSpace.xs),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: TextButton(
                onPressed: widget.isBusy ? null : _openResetPasswordSheet,
                child: Text(l10n.forgotPassword),
              ),
            ),
            Flexible(
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: accent),
                onPressed: widget.isBusy ? null : widget.onCreateAccount,
                child: Text(l10n.createAccount, textAlign: TextAlign.end),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _submit() async {
    widget.focus.release();
    if (!_formKey.currentState!.validate()) {
      setState(() => _autoValidate = true);
      return;
    }

    final auth = context.read<AuthController>();
    final error = await auth.signIn(
      email: widget.draft.loginEmail.text.trim().toLowerCase(),
      password: widget.draft.loginPassword.text,
    );

    if (!mounted) return;
    if (error == null) {
      showAppMessage(
        context,
        AppLocalizations.of(context)!.signedInSuccessfully,
      );
      return;
    }

    showAuthError(context, error);
  }

  void _openResetPasswordSheet() {
    showResetPasswordSheet(
      context,
      initialEmail: widget.draft.loginEmail.text.trim(),
    );
  }
}
