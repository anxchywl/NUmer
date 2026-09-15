import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'study_grades.dart';

// the final letter of a course with its points, large and centred
class CourseLetter extends StatelessWidget {
  const CourseLetter({super.key, required this.result, required this.note});

  final CourseResult result;
  final String note;

  @override
  Widget build(BuildContext context) {
    final points = pointsOf(AppLocalizations.of(context)!, result);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          result.letter ?? '',
          textAlign: TextAlign.center,
          style: context.text.clock.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        if (points.isNotEmpty)
          Text(
            points,
            textAlign: TextAlign.center,
            style: context.text.figureSmall,
          ),
        const SizedBox(height: NumerSpace.xs),
        Text(
          note,
          textAlign: TextAlign.center,
          style: context.text.label.copyWith(fontWeight: FontWeight.w400),
        ),
      ],
    );
  }
}
