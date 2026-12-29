import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

enum SettingsStep {
  profile,
  streak,
  look,
  tabs,
  marketplace,
  telegram,
  language,
  week,
  progress,
  alerts,
  touch,
  export,
  support,
  delete,
  phrase,
  password,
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
      NumerSheetBar(title: title, hasBack: onBack != null, onBack: onBack),
      const SizedBox(height: NumerSpace.md),
      ...children,
    ],
  );
}
