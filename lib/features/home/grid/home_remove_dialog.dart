import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const _width = 270.0;
const _duration = Duration(milliseconds: 220);

// asks in the middle of the screen, close to the tile it is about
Future<bool> showHomeRemoveDialog(BuildContext context, String name) async {
  final scheme = Theme.of(context).colorScheme;
  final removed = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: scheme.scrim.withValues(alpha: 0.2),
    transitionDuration: _duration,
    pageBuilder: (_, _, _) => Center(child: _RemoveBox(name: name)),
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
  return removed ?? false;
}

class _RemoveBox extends StatelessWidget {
  const _RemoveBox({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final title = l10n.homeRemoveTitle(name);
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
          width: _width,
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
                      l10n.homeRemoveBody,
                      textAlign: TextAlign.center,
                      style: context.text.label,
                    ),
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1, color: scheme.outlineVariant),
              _actions(context, l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actions(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _action(context, l10n.cancel, scheme.onSurface, false),
          VerticalDivider(width: 1, thickness: 1, color: scheme.outlineVariant),
          _action(context, l10n.homeWidgetRemove, scheme.error, true),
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
