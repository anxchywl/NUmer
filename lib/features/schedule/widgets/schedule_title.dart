import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

// says whether the page shows the week or builds one
class ScheduleTitle extends StatelessWidget {
  const ScheduleTitle(this.text, {super.key, this.onTap});

  final String text;

  // of a schedule being built, its name opens for a change
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: NumerMotion.of(context, NumerMotion.slow),
    layoutBuilder: (current, previous) => Stack(
      alignment: Alignment.centerLeft,
      children: [...previous, ?current],
    ),
    child: onTap == null
        ? NumerFittedTitle(text, key: ValueKey(text))
        : DefaultTextStyle.merge(
            key: ValueKey((text, true)),
            style: context.text.pageTitle,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: NumerTitleButton(label: text, onTap: onTap!),
            ),
          ),
  );
}

List<Widget> scheduleActions(
  BuildContext context, {
  required bool isBuilding,
  required VoidCallback? onSave,
  required VoidCallback onEdit,
}) {
  final l10n = AppLocalizations.of(context)!;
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
          isBuilding ? Icons.add_rounded : Icons.edit_outlined,
          key: ValueKey(isBuilding),
        ),
      ),
      tooltip: isBuilding ? l10n.courseList : l10n.buildTitle,
      onPressed: onEdit,
    ),
  ];
}
