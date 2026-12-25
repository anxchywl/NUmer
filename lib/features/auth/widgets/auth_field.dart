import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

InputDecoration authFieldDecoration(
  BuildContext context, {
  required String label,
  IconData? icon,
  Widget? suffix,
  String? helperText,
}) {
  final theme = Theme.of(context);

  return InputDecoration(
    labelText: label,
    helperText: helperText,
    // a cut off message cannot be acted on
    helperMaxLines: 3,
    errorMaxLines: 3,
    prefixIcon: icon != null ? Icon(icon) : null,
    suffixIcon: suffix,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: NumerSpace.xl,
      vertical: NumerSpace.sm,
    ),
    fillColor: theme.colorScheme.surfaceContainerHighest.withAlpha(
      ((theme.brightness == Brightness.dark ? 0.35 : 0.55) * 255).round(),
    ),
  );
}

// offstage rather than removed, so the password manager still fills all of them
class AuthFieldFold extends StatelessWidget {
  const AuthFieldFold({
    super.key,
    required this.focus,
    required this.id,
    required this.child,
  });

  final NumerSheetFocusMode focus;
  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context) => NumerFocusFold(
    hidden: false,
    child: Offstage(offstage: focus.hides(id), child: child),
  );
}
