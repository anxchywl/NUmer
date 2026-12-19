import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'auth_draft.dart';
import 'auth_field.dart';
import 'auth_validators.dart';

String registerFieldId(RegisterStep step) => 'register-${step.name}';

class RegisterField extends StatefulWidget {
  const RegisterField({
    super.key,
    required this.step,
    required this.fieldKey,
    required this.draft,
    required this.focus,
    required this.isChecked,
    required this.onSubmitted,
  });

  final RegisterStep step;
  final GlobalKey<FormFieldState<String>> fieldKey;
  final AuthDraft draft;
  final NumerSheetFocusMode focus;

  // once refused, the error follows the typing
  final bool isChecked;
  final VoidCallback onSubmitted;

  @override
  State<RegisterField> createState() => _RegisterFieldState();
}

class _RegisterFieldState extends State<RegisterField> {
  bool _isObscured = true;

  AutovalidateMode get _validation => widget.isChecked
      ? AutovalidateMode.onUserInteraction
      : AutovalidateMode.disabled;

  @override
  Widget build(BuildContext context) => switch (widget.step) {
    RegisterStep.name => _name(context),
    RegisterStep.email => _email(context),
    RegisterStep.password => _password(context),
  };

  Widget _name(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _field(
      controller: widget.draft.name,
      autofill: AutofillHints.name,
      formatters: profileNameFormatters,
      decoration: authFieldDecoration(context, label: l10n.displayName),
      validator: (value) => profileNameError(l10n, value),
    );
  }

  Widget _email(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _field(
      controller: widget.draft.email,
      autofill: AutofillHints.email,
      keyboard: TextInputType.emailAddress,
      formatters: emailInputFormatters,
      decoration: authFieldDecoration(context, label: l10n.emailAddress),
      validator: (value) {
        final trimmed = value?.trim() ?? '';
        if (trimmed.isEmpty) return l10n.enterEmail;
        if (!emailRegex.hasMatch(trimmed.toLowerCase())) {
          return l10n.invalidEmail;
        }
        return null;
      },
    );
  }

  Widget _password(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _field(
      controller: widget.draft.password,
      autofill: AutofillHints.newPassword,
      formatters: passwordInputFormatters,
      isObscured: _isObscured,
      decoration: authFieldDecoration(
        context,
        label: l10n.password,
        helperText: l10n.min8Chars,
        suffix: IconButton(
          tooltip: _isObscured ? l10n.showPassword : l10n.hidePassword,
          onPressed: () => setState(() => _isObscured = !_isObscured),
          icon: Icon(
            _isObscured
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
      ),
      validator: (value) => newPasswordError(l10n, value),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String autofill,
    required List<TextInputFormatter> formatters,
    required InputDecoration decoration,
    required FormFieldValidator<String> validator,
    TextInputType? keyboard,
    bool isObscured = false,
  }) => TextFormField(
    key: widget.fieldKey,
    focusNode: widget.focus.nodeFor(registerFieldId(widget.step)),
    controller: controller,
    autofillHints: [autofill],
    keyboardType: keyboard,
    inputFormatters: formatters,
    obscureText: isObscured,
    textAlignVertical: TextAlignVertical.center,
    textInputAction: widget.step == RegisterStep.password
        ? TextInputAction.done
        : TextInputAction.next,
    decoration: decoration,
    autovalidateMode: _validation,
    validator: validator,
    // focus is moved by hand, the next field is not on the page yet
    onEditingComplete: () {},
    onFieldSubmitted: (_) => widget.onSubmitted(),
  );
}
