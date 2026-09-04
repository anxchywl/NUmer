import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/mode_switch.dart';
import 'package:numer_app/shared/widgets/sheet_bar.dart';

enum SettingsStep {
  profile,
  look,
  language,
  week,
  progress,
  alerts,
  data,
  export,
  delete,
  phrase,
  password,
  about,
}

// a title and rows, the steps inside a pop-up lead back
class SettingsStepBody extends StatelessWidget {
  const SettingsStepBody({
    super.key,
    required this.title,
    this.onBack,
    required this.children,
  });

  final String title;

  // null on the step the pop-up opened with
  final VoidCallback? onBack;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SheetBar(title: title, hasBack: onBack != null, onBack: onBack),
      const SizedBox(height: NumerSpace.md),
      ...children,
    ],
  );
}

class SettingsChooser<T> extends StatelessWidget {
  const SettingsChooser({
    super.key,
    required this.choices,
    required this.selected,
    required this.onSelected,
  });

  final List<(T, String)> choices;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => ModeSwitch(
    labels: [for (final (_, label) in choices) label],
    selected: choices.indexWhere((choice) => choice.$1 == selected),
    onSelect: (index) {
      final (value, _) = choices[index];
      if (value != selected) onSelected(value);
    },
  );
}
