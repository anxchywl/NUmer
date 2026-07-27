import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const _duration = Duration(milliseconds: 220);

// of the screen, the rest scrolls inside
const _maximumHeight = 0.8;

// opens in the middle of what the keyboard leaves free
Future<T?> showCentredBox<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  double scrim = 0.32,
}) {
  final scheme = Theme.of(context).colorScheme;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: scheme.scrim.withValues(alpha: scrim),
    transitionDuration: _duration,
    pageBuilder: (context, _, _) => SafeArea(
      child: Padding(
        padding: MediaQuery.viewInsetsOf(context),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * _maximumHeight,
              ),
              child: SingleChildScrollView(child: builder(context)),
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (context, animation, _, child) {
      final shown = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      final reduced = MediaQuery.disableAnimationsOf(context);
      return FadeTransition(
        opacity: shown,
        child: ScaleTransition(
          scale: Tween<double>(
            begin: reduced ? 1 : 1.08,
            end: 1,
          ).animate(shown),
          child: child,
        ),
      );
    },
  );
}

// a question with cancel and one red answer
Future<bool> showConfirmBox(
  BuildContext context, {
  required String title,
  required String body,
  required String verb,
  double width = 290,
  double scrim = 0.32,
}) async {
  final confirmed = await showCentredBox<bool>(
    context,
    scrim: scrim,
    builder: (_) =>
        _ConfirmBox(title: title, body: body, verb: verb, width: width),
  );
  return confirmed ?? false;
}

class _ConfirmBox extends StatelessWidget {
  const _ConfirmBox({
    required this.title,
    required this.body,
    required this.verb,
    required this.width,
  });

  final String title;
  final String body;
  final String verb;
  final double width;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: Material(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(NumerRadius.xl),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(NumerSpace.lg),
                child: Column(
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: context.text.heading,
                    ),
                    const SizedBox(height: NumerSpace.xs),
                    Text(
                      body,
                      textAlign: TextAlign.center,
                      style: context.text.label,
                    ),
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1, color: scheme.outlineVariant),
              _actions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actions(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cancel = AppLocalizations.of(context)!.cancel;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _action(context, cancel, scheme.onSurface, false),
          VerticalDivider(width: 1, thickness: 1, color: scheme.outlineVariant),
          _action(context, verb, scheme.error, true),
        ],
      ),
    );
  }

  Widget _action(BuildContext context, String label, Color color, bool result) {
    final text = context.text;
    return Expanded(
      child: NumerPressable(
        onTap: () => Navigator.of(context).pop(result),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: (result ? text.itemStrong : text.item).copyWith(
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
