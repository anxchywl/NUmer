import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';

import '../data/auth_service.dart';
import '../screens/reset_password_sheet.dart';
import 'auth_error_text.dart';
import 'auth_field.dart';
import 'auth_validators.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key, required this.isBusy, required this.focus});

  final bool isBusy;
  final NumerSheetFocusMode focus;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _autoValidate = false;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(
      child: Form(
        key: _formKey,
        autovalidateMode: _autoValidate
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthFieldFold(
              focus: widget.focus,
              id: 'loginEmail',
              child: TextFormField(
                focusNode: widget.focus.nodeFor('loginEmail'),
                controller: _loginController,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.emailAddress,
                textAlignVertical: TextAlignVertical.center,
                autofillHints: const [AutofillHints.email],
                inputFormatters: emailInputFormatters,
                decoration: authFieldDecoration(
                  context,
                  label: AppLocalizations.of(context)!.emailAddress,
                  icon: Icons.alternate_email_outlined,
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
                controller: _passwordController,
                autofillHints: const [AutofillHints.password],
                obscureText: _obscurePassword,
                textAlignVertical: TextAlignVertical.center,
                inputFormatters: passwordInputFormatters,
                decoration: authFieldDecoration(
                  context,
                  label: AppLocalizations.of(context)!.password,
                  icon: Icons.lock_outline,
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
        ),
      ),
    );
  }

  Widget _actions(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 12),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: widget.isBusy ? null : _openResetPasswordSheet,
          child: Text(AppLocalizations.of(context)!.forgotPassword),
        ),
      ),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: widget.isBusy ? null : _submit,
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(AppLocalizations.of(context)!.signIn),
        ),
      ),
    ],
  );

  Future<void> _submit() async {
    widget.focus.release();
    if (!_formKey.currentState!.validate()) {
      setState(() => _autoValidate = true);
      return;
    }

    final auth = context.read<AuthController>();
    final error = await auth.signIn(
      email: _loginController.text.trim().toLowerCase(),
      password: _passwordController.text,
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
    showResetPasswordSheet(context, initialEmail: _loginController.text.trim());
  }
}
