import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';

// how a course begins, the other half stays one tap away
class StartChoice extends StatelessWidget {
  const StartChoice({super.key, required this.onChoose});

  final ValueChanged<CourseHalf> onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: NumerSpace.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NumerSpace.sm,
        children: [
          FilledButton(
            onPressed: () => onChoose(CourseHalf.time),
            child: Text(l10n.courseTrackTime),
          ),
          FilledButton(
            onPressed: () => onChoose(CourseHalf.grades),
            child: Text(l10n.courseSetUpGrades),
          ),
        ],
      ),
    );
  }
}
