import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

// says whether the page shows the week or builds one
class ScheduleTitle extends StatelessWidget {
  const ScheduleTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: NumerMotion.of(context, NumerMotion.slow),
    layoutBuilder: (current, previous) => Stack(
      alignment: Alignment.centerLeft,
      children: [...previous, ?current],
    ),
    child: NumerFittedTitle(text, key: ValueKey(text)),
  );
}

List<Widget> scheduleActions(
  BuildContext context, {
  required bool isBuilding,
  required bool hasPicks,
  required VoidCallback? onSave,
  required VoidCallback onEdit,
}) {
  final l10n = AppLocalizations.of(context)!;
  final isAdding = isBuilding || !hasPicks;
  return [
    NumerSheetBarAction(
      icon: Icons.check_rounded,
      tooltip: l10n.save,
      isShown: onSave != null,
      onPressed: onSave,
    ),
    NumerIconAction(
      icon: AnimatedSwitcher(
        duration: NumerMotion.of(context, NumerMotion.slow),
        child: Icon(
          isAdding ? Icons.add_rounded : Icons.edit_outlined,
          key: ValueKey(isAdding),
        ),
      ),
      tooltip: isBuilding ? l10n.courseList : l10n.buildTitle,
      onPressed: onEdit,
    ),
  ];
}
