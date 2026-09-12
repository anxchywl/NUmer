import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';

import '../data/auth_service.dart';
import 'auth_error_text.dart';
import 'auth_field.dart';
import 'auth_validators.dart';

final _displayNameInputFormatter = FilteringTextInputFormatter.allow(
  RegExp(r'[A-Za-z0-9 ]'),
);
bool _isValidDisplayName(String value) {
  if (value.length < 2 || value.length > 30) return false;
  // Allow letters, numbers, spaces, hyphens, and apostrophes
  return RegExp(r"^[A-Za-z0-9 '\-]+$").hasMatch(value);
}

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key, required this.isBusy, required this.focus});

  final bool isBusy;
  final NumerSheetFocusMode focus;

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _autoValidate = false;

  @override
  void dispose() {
    _displayNameController.dispose();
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
              id: 'registerName',
              child: TextFormField(
                focusNode: widget.focus.nodeFor('registerName'),
                controller: _displayNameController,
                textInputAction: TextInputAction.next,
                textAlignVertical: TextAlignVertical.center,
                autofillHints: const [AutofillHints.name],
                inputFormatters: [
                  LengthLimitingTextInputFormatter(30),
                  _displayNameInputFormatter,
                ],
                decoration: authFieldDecoration(
                  context,
                  label: AppLocalizations.of(context)!.displayName,
                  icon: Icons.person_outline,
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.length < 2) {
                    return AppLocalizations.of(context)!.displayNameLength;
                  }
                  if (!_isValidDisplayName(trimmed)) {
                    return AppLocalizations.of(
                      context,
                    )!.displayNameInvalidChars;
                  }
                  return null;
                },
                onFieldSubmitted: (_) => widget.focus.moveTo('registerEmail'),
              ),
            ),
            NumerFocusGap(hidden: widget.focus.hidesChrome),
            AuthFieldFold(
              focus: widget.focus,
              id: 'registerEmail',
              child: TextFormField(
                focusNode: widget.focus.nodeFor('registerEmail'),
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
                onFieldSubmitted: (_) =>
                    widget.focus.moveTo('registerPassword'),
              ),
            ),
            NumerFocusGap(hidden: widget.focus.hidesChrome),
            AuthFieldFold(
              focus: widget.focus,
              id: 'registerPassword',
              child: TextFormField(
                focusNode: widget.focus.nodeFor('registerPassword'),
                controller: _passwordController,
                autofillHints: const [AutofillHints.newPassword],
                obscureText: _obscurePassword,
                textAlignVertical: TextAlignVertical.center,
                inputFormatters: passwordInputFormatters,
                decoration: authFieldDecoration(
                  context,
                  label: AppLocalizations.of(context)!.password,
                  icon: Icons.lock_outline,
                  helperText: AppLocalizations.of(context)!.min8Chars,
                  suffix: IconButton(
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
                validator: (value) =>
                    newPasswordError(AppLocalizations.of(context)!, value),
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
      const SizedBox(height: 28),
      FilledButton.icon(
        onPressed: widget.isBusy ? null : _submit,
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(AppLocalizations.of(context)!.createAccount),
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
    final error = await auth.register(
      email: _loginController.text.trim().toLowerCase(),
      displayName: _displayNameController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (error != null) showAuthError(context, error);
  }
}
