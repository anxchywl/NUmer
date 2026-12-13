import 'package:intl/intl.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';

final _utc = DateFormat("yyyyMMdd'T'HHmmss'Z'");

// the sessions as an icalendar file, rfc 5545
String sessionsCalendar(
  AppLocalizations l10n, {
  required List<Map<String, dynamic>> sessions,
  required Map<String, String> courseNames,
  required DateTime writtenAt,
}) => [
  'BEGIN:VCALENDAR',
  'VERSION:2.0',
  'PRODID:-//Numer App//NONSGML//EN',
  'CALSCALE:GREGORIAN',
  'METHOD:PUBLISH',
  for (final session in sessions)
    ..._event(
      l10n,
      session,
      courseNames[session['courseId']] ?? l10n.unknownCourse,
      writtenAt,
    ),
  'END:VCALENDAR',
].map((line) => '$line\r\n').join();

List<String> _event(
  AppLocalizations l10n,
  Map<String, dynamic> session,
  String course,
  DateTime writtenAt,
) {
  final kind = _kindLabel(l10n, session['kind'] as String?);
  final details = [
    '${l10n.duration}: ${formatDuration(l10n, session['seconds'] as int)}',
    ?kind,
  ];
  return [
    'BEGIN:VEVENT',
    'UID:${session['id']}',
    'DTSTAMP:${_utc.format(writtenAt.toUtc())}',
    'DTSTART:${_utc.format((session['startUtc'] as DateTime).toUtc())}',
    'DTEND:${_utc.format((session['endUtc'] as DateTime).toUtc())}',
    'SUMMARY:${_escaped('${l10n.studiedLabel} $course')}',
    'DESCRIPTION:${_escaped(details.join('\n'))}',
    'STATUS:CONFIRMED',
    'END:VEVENT',
  ];
}

String? _kindLabel(AppLocalizations l10n, String? kind) => switch (kind) {
  'timer' => l10n.timerTab,
  'stopwatch' => l10n.stopwatchTab,
  'pomodoro' => l10n.pomodoroTab,
  'manual' || 'manual recording' => l10n.workByHand,
  _ => null,
};

String _escaped(String text) => text
    .replaceAllMapped(RegExp(r'[\\;,]'), (sign) => '\\${sign[0]}')
    .replaceAll(RegExp(r'\r\n|\r|\n'), r'\n');
