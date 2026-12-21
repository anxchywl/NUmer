import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/class_timetable.dart';
import 'class_texts.dart';

const _size = 36.0;
const _letters = 'ABCD';

class ScheduleOptions extends StatelessWidget {
  const ScheduleOptions({
    super.key,
    required this.terms,
    required this.selectedTerm,
    required this.onTerm,
    required this.variants,
    required this.selectedVariant,
    required this.onVariant,
    required this.onAdd,
    required this.onDelete,
  });

  final List<ClassTerm> terms;
  final ClassTerm? selectedTerm;
  final ValueChanged<ClassTerm> onTerm;
  final List<String> variants;
  final String? selectedVariant;
  final ValueChanged<String> onVariant;
  final VoidCallback? onAdd;
  final ValueChanged<String>? onDelete;

  Future<void> _delete(BuildContext context, int index, String id) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showNumerConfirm(
      context,
      title: l10n.scheduleDeleteVariant(_letters[index]),
      confirmLabel: l10n.delete,
      destructive: true,
    );
    if (context.mounted && confirmed) onDelete?.call(id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        NumerModeSwitch(
          labels: [
            for (final term in terms)
              semesterText(l10n, term, short: terms.length == 4),
          ],
          selected: selectedTerm == null ? -1 : terms.indexOf(selectedTerm!),
          onSelect: (index) => onTerm(terms[index]),
        ),
        if (variants.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: NumerSpace.xs),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: NumerSpace.xs,
              children: [
                for (final (index, id) in variants.indexed)
                  Semantics(
                    selected: selectedVariant == id,
                    child: _button(
                      scheme,
                      isSelected: selectedVariant == id,
                      onTap: () => onVariant(id),
                      onHold: onDelete == null
                          ? null
                          : () => unawaited(_delete(context, index, id)),
                      child: Text(_letters[index]),
                    ),
                  ),
                if (onAdd != null)
                  Tooltip(
                    message: l10n.scheduleAddVariant,
                    child: _button(
                      scheme,
                      onTap: onAdd!,
                      child: const Icon(Icons.add_rounded),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _button(
    ColorScheme scheme, {
    required VoidCallback onTap,
    required Widget child,
    bool isSelected = false,
    VoidCallback? onHold,
  }) => TextButton(
    onPressed: onTap,
    onLongPress: onHold,
    style: TextButton.styleFrom(
      fixedSize: const Size.square(_size),
      minimumSize: Size.zero,
      tapTargetSize: MaterialTapTargetSize.padded,
      padding: EdgeInsets.zero,
      shape: const CircleBorder(),
      backgroundColor: isSelected ? null : scheme.surfaceContainer,
    ).merge(isSelected ? NumerTheme.chosen(scheme) : null),
    child: child,
  );
}
