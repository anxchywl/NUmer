import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/auth/data/auth_service.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'auth_error_text.dart';

Future<void> showReviewerSheet(BuildContext context) => showNumerSheet<void>(
  context,
  title: AppLocalizations.of(context)!.signIn,
  builder: (_) => const _ReviewerForm(),
);

class _ReviewerForm extends StatefulWidget {
  const _ReviewerForm();

  @override
  State<_ReviewerForm> createState() => _ReviewerFormState();
}

class _ReviewerFormState extends State<_ReviewerForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  AuthErrorKind? _error;

  bool get _isFilled =>
      _email.text.trim().isNotEmpty && _password.text.isNotEmpty;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_isFilled) return;
    setState(() => _error = null);
    final error = await context.read<AuthController>().signInAsReviewer(
      _email.text,
      _password.text,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
    } else if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isBusy = context.select<AuthController, bool>((auth) => auth.isBusy);
    final error = _error;
    final style = context.text.heading.copyWith(fontWeight: FontWeight.w400);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _email,
          enabled: !isBusy,
          autocorrect: false,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() {}),
          style: style,
          decoration: numerFieldDecoration(
            context,
            isOnSheet: true,
            hint: l10n.emailAddress,
          ),
        ),
        const SizedBox(height: NumerSpace.md),
        TextField(
          controller: _password,
          enabled: !isBusy,
          obscureText: true,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
          style: style,
          decoration: numerFieldDecoration(
            context,
            isOnSheet: true,
            hint: l10n.password,
            error: error == null ? null : authErrorText(l10n, error),
          ),
        ),
        const SizedBox(height: NumerSpace.lg),
        FilledButton(
          onPressed: _isFilled && !isBusy ? _submit : null,
          child: NumerButtonChild(
            label: l10n.signIn,
            loading: isBusy,
            loadingHint: l10n.loadingHint,
          ),
        ),
      ],
    );
  }
}
