import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/spring_value.dart';

import 'settings_step.dart';

const _rowHeight = 56.0;

// one setting and what it can be, choosing closes the pop-up
class ChoiceStep<T> extends StatelessWidget {
  const ChoiceStep({
    super.key,
    required this.title,
    required this.choices,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final List<(T, String)> choices;
  final T selected;
  final ValueChanged<T> onSelected;

  void _choose(BuildContext context, T value) {
    HapticFeedback.selectionClick();
    Navigator.of(context).pop();
    if (value != selected) onSelected(value);
  }

  @override
  Widget build(BuildContext context) => SettingsStepBody(
    title: title,
    children: [
      for (final (value, label) in choices)
        NumerPressable(
          selected: value == selected,
          onTap: () => _choose(context, value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _rowHeight),
            child: Row(
              spacing: NumerSpace.md,
              children: [
                Expanded(child: Text(label, style: context.text.itemStrong)),
                SpringValue(
                  value: value == selected ? 1 : 0,
                  builder: (context, scale) => Transform.scale(
                    scale: scale,
                    child: Icon(
                      Icons.check_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}
