import 'package:flutter/material.dart';
import 'package:intl/date_symbols.dart';
import 'package:intl/intl.dart';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';

import 'week_face_data.dart';

class WeekTexts {
  WeekTexts(BuildContext context, this.data)
    : l10n = AppLocalizations.of(context)!,
      _symbols = DateFormat(
        null,
        Localizations.localeOf(context).toString(),
      ).dateSymbols;

  final WeekFaceData data;
  final AppLocalizations l10n;
  final DateSymbols _symbols;

  List<String> get dayLetters => [
    for (var i = 0; i < 7; i++)
      _symbols.STANDALONENARROWWEEKDAYS[data.start.addDays(i).weekday % 7],
  ];

  // the month of each week that is the first one with a day of that month
  List<String?> monthLabels(int firstDay) {
    final labels = <String?>[];
    int? shown;
    for (var day = firstDay; day < data.days.length; day += 7) {
      final month = data.start.addDays(day).month;
      labels.add(month == shown ? null : _monthName(month));
      shown = month;
    }
    return labels;
  }

  String _monthName(int month) =>
      _capital(_symbols.STANDALONESHORTMONTHS[month - 1].replaceAll('.', ''));

  String dayName(int dayOfWeek) => _capital(
    _symbols.STANDALONEWEEKDAYS[data.start.addDays(dayOfWeek).weekday % 7],
  );

  String _capital(String word) => toBeginningOfSentenceCase(word);

  String? get difference {
    final change = data.difference;
    if (change == null) return null;
    // less than a minute would read as up 0 min
    if (change.abs() < 60) return l10n.homeWeekSame;
    final time = formatDuration(l10n, change.abs()).replaceAll(' ', '\u00a0');
    return change > 0 ? l10n.homeWeekUp(time) : l10n.homeWeekDown(time);
  }

  String get semantics {
    if (data.isFresh) return '${l10n.homeWeekTitle}, ${l10n.homeWeekStarts}';
    final best = data.bestDay;
    final top = data.topCourse;
    return [
      l10n.homeWeekTitle,
      formatDuration(l10n, data.total),
      ?difference,
      if (best != null)
        '${l10n.bestDay} ${dayName(best)} '
            '${formatDuration(l10n, data.thisWeek[best])}',
      if (top != null)
        '${l10n.homeWeekTopCourse} ${top.name} '
            '${formatDuration(l10n, top.seconds)}',
    ].join(', ');
  }
}
