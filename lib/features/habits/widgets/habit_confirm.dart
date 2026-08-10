import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const _width = 270.0;
const _duration = Duration(milliseconds: 220);

enum HabitAnswerTone { main, plain, danger }

typedef HabitAnswer<T> = ({String label, T value, HabitAnswerTone tone});

// asks in the middle of the screen, the answers stand under each other
Future<T?> showHabitConfirm<T>(
  BuildContext context, {
  required String title,
  required String body,
  required List<HabitAnswer<T>> answers,
}) {
  final scheme = Theme.of(context).colorScheme;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: scheme.scrim.withValues(alpha: 0.2),
    transitionDuration: NumerMotion.of(context, _duration),
    pageBuilder: (_, _, _) => SafeArea(
      child: Center(
        child: _ConfirmBox(title: title, body: body, answers: answers),
      ),
    ),
    transitionBuilder: (context, animation, _, child) {
      final shown = CurvedAnimation(parent: animation, curve: Curves.easeOut);
      return FadeTransition(
        opacity: shown,
        child: ScaleTransition(
          scale: Tween<double>(begin: 1.08, end: 1).animate(shown),
          child: child,
        ),
      );
    },
  );
}

class _ConfirmBox<T> extends StatelessWidget {
  const _ConfirmBox({
    required this.title,
    required this.body,
    required this.answers,
  });

  final String title;
  final String body;
  final List<HabitAnswer<T>> answers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
          width: _width,
          child: SingleChildScrollView(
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
                for (final answer in answers) ..._action(context, answer),
                ..._action(context, (
                  label: l10n.cancel,
                  value: null,
                  tone: HabitAnswerTone.plain,
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _action(BuildContext context, HabitAnswer<T?> answer) {
    final scheme = Theme.of(context).colorScheme;
    final text = context.text;
    return [
      Divider(height: 1, thickness: 1, color: scheme.outlineVariant),
      NumerPressable(
        onTap: () => Navigator.of(context).pop(answer.value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            child: Text(
              answer.label,
              textAlign: TextAlign.center,
              style: switch (answer.tone) {
                HabitAnswerTone.main => text.itemStrong.copyWith(
                  color: scheme.primary,
                ),
                HabitAnswerTone.plain => text.item.copyWith(
                  color: scheme.onSurface,
                ),
                HabitAnswerTone.danger => text.item.copyWith(
                  color: scheme.error,
                ),
              },
            ),
          ),
        ),
      ),
    ];
  }
}
