import 'package:numer_app/l10n/app_localizations.dart';

import 'grade_need.dart';

String gradeNeedText(AppLocalizations l10n, GradeNeed need) {
  final (percent, letter) = (need.percent, need.letter);
  final on = switch (need.on?.trim()) {
    '' => null,
    final name? when l10n.localeName == 'en' => _midSentence(name),
    final name => name,
  };
  return switch (need.kind) {
    GradeNeedKind.nothingLeft => l10n.gradesNothingLeft,
    GradeNeedKind.safe => l10n.gradesSafe(letter),
    GradeNeedKind.outOfReach => l10n.gradesOutOfReach,
    GradeNeedKind.keep =>
      on == null
          ? l10n.gradesNeedLeft('$percent', letter, percent)
          : l10n.gradesNeedOn('$percent', on, letter, percent),
    GradeNeedKind.pass =>
      on == null
          ? l10n.gradesPassLeft('$percent', letter, percent)
          : l10n.gradesPassOn('$percent', on, letter, percent),
  };
}

// "Final" is a word here, "SQL quiz" keeps its capitals
String _midSentence(String name) {
  final word = name.split(' ').first;
  final isPlain = word.substring(1) == word.substring(1).toLowerCase();
  return isPlain && word.length > 1
      ? name.substring(0, 1).toLowerCase() + name.substring(1)
      : name;
}
