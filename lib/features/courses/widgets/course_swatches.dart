import 'package:flutter/material.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../course_format.dart';

// in the order of courseColorChoices
const courseColorNames = [
  'red',
  'orange',
  'yellow',
  'green',
  'blue',
  'indigo',
  'violet',
  'lime',
  'teal',
  'cyan',
  'brown',
  'magenta',
  'pink',
];

List<(Color, String)> namedCourseColors(AppLocalizations l10n) => [
  for (final (index, choice) in courseColorChoices.indexed)
    (choice, l10n.courseColorName(courseColorNames[index])),
];
