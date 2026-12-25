import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'package:numer_app/core/campus/campus_time.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../data/class_timetable.dart';

const scheduleSide = 18.0;

String clockText(int minute) =>
    '${'${minute ~/ 60}'.padLeft(2, '0')}:${'${minute % 60}'.padLeft(2, '0')}';

String spanText(AppLocalizations l10n, ClassMeet meet) =>
    l10n.roomsSpan(clockText(meet.from), clockText(meet.to));

// what the registrar shortens, an unknown kind stays as it writes it
String kindText(AppLocalizations l10n, String kind) => switch (kind) {
  'L' => l10n.classLecture,
  'Lb' || 'ChLb' || 'CLb' || 'PLb' => l10n.classLab,
  'S' => l10n.classSeminar,
  'R' => l10n.classRecitation,
  'Int' => l10n.classInternship,
  'IS' => l10n.classIndependent,
  'T' => l10n.classTutorial,
  'Wsh' => l10n.classWorkshop,
  'Th' || 'ThDef' => l10n.classThesis,
  _ => kind,
};

String roomText(AppLocalizations l10n, String room) =>
    room == onlineRoom ? l10n.scheduleOnline : room;

// null where the registrar tells no numbers
String? seatsText(AppLocalizations l10n, ClassSection section) =>
    !section.hasSeats
    ? null
    : section.isFull
    ? l10n.classFull
    : l10n.classSeatsLeft(section.seatsLeft);

// seats go fast while students register, so the hour of the count is told
String? seatsTextAt(
  BuildContext context,
  ClassSection section, {
  required DateTime at,
  required DateTime today,
}) {
  final l10n = AppLocalizations.of(context)!;
  final seats = seatsText(l10n, section);
  if (seats == null) return null;
  final (:day, :minute) = campusTime(at);
  final language = Localizations.localeOf(context).languageCode;
  final time = [
    if (day != today) DateFormat.MMMd(language).format(day),
    clockText(minute),
  ].join(', ');
  return l10n.scheduleSeatsAt(seats, time);
}

// the first of the codes a course of two schools has
String shortCode(String code) => code.split('/').first;

String semesterText(
  AppLocalizations l10n,
  ClassTerm term, {
  bool short = false,
}) {
  final fullYear = '${term.from.year}';
  final year = short ? '’${fullYear.substring(fullYear.length - 2)}' : fullYear;
  return switch (term.from.month) {
    <= 4 => l10n.semesterSpring(year),
    <= 7 => l10n.semesterSummer(year),
    _ => l10n.semesterFall(year),
  };
}

String _named(BuildContext context, String pattern, int weekday) =>
    toBeginningOfSentenceCase(
      DateFormat(
        pattern,
        Localizations.localeOf(context).languageCode,
      ).format(DateTime.utc(2024, 1, weekday)),
    );

// the first of january 2024 is a monday
String weekdayShort(BuildContext context, int weekday) =>
    _named(context, 'EEE', weekday);

String weekdayLong(BuildContext context, int weekday) =>
    _named(context, 'EEEE', weekday);

String dayLong(BuildContext context, DateTime day) => toBeginningOfSentenceCase(
  DateFormat.MMMMEEEEd(
    Localizations.localeOf(context).languageCode,
  ).format(day),
);

// weekdays at one time stand together, "Mon, Wed" and the hours
List<({String days, ClassMeet meet})> meetLines(
  BuildContext context,
  List<ClassMeet> meets,
) {
  final lines = <({List<int> days, ClassMeet meet})>[];
  for (final meet in meets) {
    final same = lines.where(
      (line) =>
          line.meet.from == meet.from &&
          line.meet.to == meet.to &&
          line.meet.room == meet.room,
    );
    if (same.isEmpty) {
      lines.add((days: [meet.weekday], meet: meet));
    } else if (!same.first.days.contains(meet.weekday)) {
      same.first.days.add(meet.weekday);
    }
  }
  return [
    for (final line in lines)
      (
        days: [
          for (final day in line.days..sort()) weekdayShort(context, day),
        ].join(', '),
        meet: line.meet,
      ),
  ];
}
