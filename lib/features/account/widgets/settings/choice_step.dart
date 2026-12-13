import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/choice_row.dart';

import 'settings_step.dart';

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
    NumerFeedback.play(NumerTouch.pick);
    Navigator.of(context).pop();
    if (value != selected) onSelected(value);
  }

  @override
  Widget build(BuildContext context) => SettingsStepBody(
    title: title,
    children: [
      for (final (value, label) in choices)
        ChoiceRow(
          label: label,
          isChosen: value == selected,
          onTap: () => _choose(context, value),
        ),
    ],
  );
}
