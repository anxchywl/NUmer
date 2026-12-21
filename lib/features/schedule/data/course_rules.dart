import 'dart:convert';

import 'package:flutter/foundation.dart';

// in the words of the registrar, empty when it says nothing
@immutable
class CourseRules {
  const CourseRules({
    required this.before,
    required this.together,
    required this.instead,
    required this.priorities,
  });

  factory CourseRules.fromJson(List<dynamic> json) {
    final facts = json.cast<String>();
    return CourseRules(
      before: facts[0],
      together: facts[1],
      instead: facts[2],
      priorities: facts.sublist(3),
    );
  }

  final String before;
  final String together;
  final String instead;

  // who registers first, second and so on
  final List<String> priorities;

  bool get hasPriorities => priorities.any((who) => who.isNotEmpty);
}

class CourseRulebook {
  const CourseRulebook(this._terms);

  static const empty = CourseRulebook({});

  static CourseRulebook parse(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    if (json['version'] != 1) {
      throw const FormatException('unknown requirements version');
    }
    return CourseRulebook((json['terms'] as Map).cast<String, dynamic>());
  }

  final Map<String, dynamic> _terms;

  // a course of two schools has two codes, the registrar may know only one
  CourseRules? of(String termId, String code) {
    final term = _terms[termId] as Map<String, dynamic>?;
    if (term == null) return null;
    for (final name in [code, ...code.split('/')]) {
      final found = term[name.trim()];
      if (found != null) return CourseRules.fromJson(found as List);
    }
    return null;
  }
}
