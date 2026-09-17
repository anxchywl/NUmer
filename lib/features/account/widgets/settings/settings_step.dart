import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/sheet_bar.dart';

enum SettingsStep {
  profile,
  look,
  tabs,
  language,
  week,
  progress,
  alerts,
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
      SheetBar(title: title, hasBack: onBack != null, onBack: onBack),
      const SizedBox(height: NumerSpace.md),
      ...children,
    ],
  );
}
