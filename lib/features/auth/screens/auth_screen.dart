import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/auth/data/auth_service.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../widgets/auth_brand.dart';
import '../widgets/auth_error_text.dart';
import '../widgets/auth_toggles.dart';
import '../widgets/reviewer_sheet.dart';

const _maxWidth = 520.0;
const _logoSize = 20.0;
const _logoAsset = 'assets/brand/google.png';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(NumerSpace.xl),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - NumerSpace.xl * 2,
                    maxWidth: _maxWidth,
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [SizedBox.shrink(), AuthBrand(), _SignIn()],
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            top: NumerSpace.sm,
            left: NumerSpace.md,
            child: AuthThemeToggle(),
          ),
          const Positioned(
            top: NumerSpace.sm,
            right: NumerSpace.md,
            child: AuthLanguageToggle(),
          ),
        ],
      ),
    ),
  );
}

class _SignIn extends StatelessWidget {
  const _SignIn();

  Future<void> _submit(BuildContext context) async {
    final error = await context.read<AuthController>().signInWithGoogle();
    if (error == null || !context.mounted) return;
    showAuthError(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isBusy = context.select<AuthController, bool>((auth) => auth.isBusy);
    final allowsReviewer = context.read<AuthController>().allowsReviewer;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: isBusy ? null : () => _submit(context),
          child: NumerButtonChild(
            icon: Image.asset(
              _logoAsset,
              width: _logoSize,
              height: _logoSize,
              excludeFromSemantics: true,
            ),
            label: l10n.authContinueWithGoogle,
            loading: isBusy,
            loadingHint: l10n.loadingHint,
          ),
        ),
        const SizedBox(height: NumerSpace.md),
        GestureDetector(
          excludeFromSemantics: true,
          onLongPress: allowsReviewer && !isBusy
              ? () => showReviewerSheet(context)
              : null,
          child: Text(
            l10n.authUniversityHint,
            textAlign: TextAlign.center,
            style: context.text.meta,
          ),
        ),
      ],
    );
  }
}
