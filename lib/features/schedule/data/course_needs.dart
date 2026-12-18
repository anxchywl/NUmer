import 'package:flutter/foundation.dart';

final _graded = RegExp(r'^([A-Z]+ \d+\w*(?:/[A-Z]+ \d+\w*)*) (.+) \((.+)\)$');
final _numbered = RegExp(r'^Subject "(.+)" BETWEEN (\d+) and (\d+)$');
const _above = ' and above';

// a course, or a test, the registrar names in a requirement
@immutable
class CourseNeed {
  const CourseNeed(
    this.code, {
    this.title = '',
    this.grade = '',
    this.isAtLeast = false,
  });

  factory CourseNeed.parse(String text) {
    if (_numbered.firstMatch(text) case final found?) {
      return CourseNeed('${found[1]} ${found[2]}–${found[3]}');
    }
    final found = _graded.firstMatch(text);
    if (found == null) return CourseNeed(text.replaceAll('"', ''));
    final grade = found[3]!;
    return CourseNeed(
      found[1]!,
      title: found[2]!,
      grade: grade.replaceFirst(_above, ''),
      isAtLeast: grade.endsWith(_above),
    );
  }

  final String code;
  final String title;
  final String grade;
  final bool isAtLeast;
}

// every group is needed and any one course of a group is enough,
// null when the words mix both so that only they tell what is meant
List<List<CourseNeed>>? needsOf(String text) {
  final all = _bare(text);
  final needed = _split(all, 'AND');
  if (needed.length > 1 && _split(all, 'OR').length > 1) return null;
  final groups = [
    for (final group in needed) _split(_bare(group), 'OR').map(_bare).toList(),
  ];
  bool isOne(String text) =>
      _split(text, 'AND').length == 1 && _split(text, 'OR').length == 1;
  if (!groups.every((group) => group.every(isOne))) return null;
  return [
    for (final group in groups)
      [for (final one in group) CourseNeed.parse(one)],
  ];
}

// without the brackets around all of it
String _bare(String text) {
  if (!text.startsWith('(') || !text.endsWith(')')) return text;
  var depth = 0;
  for (var at = 0; at < text.length - 1; at++) {
    if (text[at] == '(') depth++;
    if (text[at] == ')') depth--;
    if (depth == 0) return text;
  }
  return _bare(text.substring(1, text.length - 1));
}

// only between brackets, not inside them
List<String> _split(String text, String word) {
  final parts = <String>[];
  var (depth, from) = (0, 0);
  for (var at = 0; at < text.length; at++) {
    if (text[at] == '(') depth++;
    if (text[at] == ')') depth--;
    if (depth > 0 || !text.startsWith(' $word ', at)) continue;
    parts.add(text.substring(from, at));
    from = at + word.length + 2;
  }
  return parts..add(text.substring(from));
}
