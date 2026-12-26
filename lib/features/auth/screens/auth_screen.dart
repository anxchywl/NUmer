import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/auth/data/auth_service.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';

import '../widgets/auth_draft.dart';
import '../widgets/auth_toggles.dart';
import '../widgets/login_form.dart';
import '../widgets/register_form.dart';

const _maxWidth = 520.0;

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _focus = NumerSheetFocusMode();
  final _draft = AuthDraft();

  // null is the sign-in page
  RegisterStep? _step;

  @override
  void dispose() {
    _focus.dispose();
    _draft.dispose();
    super.dispose();
  }

  void _show(RegisterStep? step) {
    _focus.release();
    setState(() => _step = step);
  }

  void _back() {
    final step = _step!;
    _show(step.index == 0 ? null : RegisterStep.values[step.index - 1]);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _step == null,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _back();
    },
    child: SheetFocusBuilder(focus: _focus, builder: _page),
  );

  Widget _page(BuildContext context) {
    final step = _step;
    final isBusy = context.watch<AuthController>().isBusy;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            _scrolled(
              step == null
                  ? LoginForm(
                      key: const ValueKey('login'),
                      draft: _draft,
                      focus: _focus,
                      isBusy: isBusy,
                      onCreateAccount: () => _show(RegisterStep.name),
                    )
                  : RegisterForm(
                      key: const ValueKey('register'),
                      draft: _draft,
                      focus: _focus,
                      isBusy: isBusy,
                      step: step,
                      onStep: (next) => setState(() => _step = next),
                      onBack: _back,
                    ),
            ),
            if (step == null && !_focus.hidesChrome) ...const [
              Positioned(
                top: NumerSpace.sm,
                left: NumerSpace.md,
                child: AuthThemeToggle(),
              ),
              Positioned(
                top: NumerSpace.sm,
                right: NumerSpace.md,
                child: AuthLanguageToggle(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // the page fills the screen and scrolls once large text or the keyboard need more
  Widget _scrolled(Widget form) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      // what is typed stands right over the keyboard
      reverse: _focus.hidesChrome,
      padding: const EdgeInsets.all(NumerSpace.xl),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight - NumerSpace.xl * 2,
            maxWidth: _maxWidth,
          ),
          child: form,
        ),
      ),
    ),
  );
}
