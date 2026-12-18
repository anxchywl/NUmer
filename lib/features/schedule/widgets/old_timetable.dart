import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'class_texts.dart';
import 'day_classes.dart';

// said once beside the classes when no newer timetable came for days
class OldTimetable extends StatelessWidget {
  const OldTimetable(this.day, {super.key});

  final DateTime day;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: scheduleSide,
      vertical: NumerSpace.md,
    ),
    child: Text(
      AppLocalizations.of(context)!.scheduleOld(dayLong(context, day)),
      textAlign: TextAlign.center,
      style: context.text.label,
    ),
  );
}
