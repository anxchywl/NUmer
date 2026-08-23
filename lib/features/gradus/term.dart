import 'package:flutter/material.dart';

import 'package:numer_app/l10n/app_localizations.dart';

enum Season { spring, summer, fall }

@immutable
class Term implements Comparable<Term> {
  const Term(this.year, this.season);

  factory Term.on(DateTime day) => Term(day.year, switch (day.month) {
    >= DateTime.august => Season.fall,
    >= DateTime.june => Season.summer,
    _ => Season.spring,
  });

  // null for a name somebody made up, a name may be from another language
  static Term? parse(String name) {
    final year = int.tryParse(RegExp(r'\d{4}').stringMatch(name) ?? '');
    if (year == null) return null;
    final wanted = name.trim().toLowerCase();
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final season in Season.values) {
        final term = Term(year, season);
        if (term.name(l10n).toLowerCase() == wanted) return term;
      }
    }
    return null;
  }

  final int year;
  final Season season;

  // summer is the exception, so it is not suggested
  Term get next => season == Season.fall
      ? Term(year + 1, Season.spring)
      : Term(year, Season.fall);

  String name(AppLocalizations l10n) => switch (season) {
    Season.spring => l10n.semesterSpring('$year'),
    Season.summer => l10n.semesterSummer('$year'),
    Season.fall => l10n.semesterFall('$year'),
  };

  @override
  int compareTo(Term other) => _order.compareTo(other._order);

  int get _order => year * Season.values.length + season.index;

  @override
  bool operator ==(Object other) => other is Term && other._order == _order;

  @override
  int get hashCode => _order;
}
