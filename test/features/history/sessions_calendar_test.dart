import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/history/data/sessions_calendar.dart';
import 'package:numer_app/l10n/app_localizations.dart';

String _file(String language, String course, {String? kind = 'timer'}) =>
    sessionsCalendar(
      lookupAppLocalizations(Locale(language)),
      sessions: [
        {
          'id': 's1',
          'courseId': 'math',
          'startUtc': DateTime.utc(2026, 5, 4, 9),
          'endUtc': DateTime.utc(2026, 5, 4, 10, 30),
          'seconds': 5400,
          'kind': kind,
        },
      ],
      courseNames: {'math': course},
      writtenAt: DateTime.utc(2026, 5, 6),
    );

List<String> _lines(String file) => file.split('\r\n');

void main() {
  test('lines end the way calendars ask for', () {
    final file = _file('en', 'Math');
    expect(file, endsWith('END:VCALENDAR\r\n'));
    expect(file.replaceAll('\r\n', ''), isNot(contains('\n')));
    expect(
      _lines(file),
      containsAllInOrder([
        'UID:s1',
        'DTSTAMP:20260506T000000Z',
        'DTSTART:20260504T090000Z',
        'DTEND:20260504T103000Z',
        'SUMMARY:Studied Math',
        r'DESCRIPTION:Duration: 1 h 30 min\nTimer',
      ]),
    );
  });

  test('a name with signs of the format stays one text', () {
    expect(
      _lines(_file('en', 'C++, part\\2; lab\nnight')),
      contains(r'SUMMARY:Studied C++\, part\\2\; lab\nnight'),
    );
  });

  test('the details are in the language of the app', () {
    for (final (language, kind, text) in [
      ('ru', 'stopwatch', r'Длительность: 1 ч 30 мин\nСекундомер'),
      ('ru', 'manual recording', r'Длительность: 1 ч 30 мин\nВручную'),
      ('ru', null, 'Длительность: 1 ч 30 мин'),
      ('kk', 'pomodoro', r'Ұзақтығы: 1 сағ 30 мин\nПомодоро'),
    ]) {
      expect(
        _lines(_file(language, 'Math', kind: kind)),
        contains('DESCRIPTION:$text'),
      );
    }
  });

  test('a course that is gone is named so', () {
    final file = sessionsCalendar(
      lookupAppLocalizations(const Locale('ru')),
      sessions: [
        {
          'id': 's1',
          'courseId': 'gone',
          'startUtc': DateTime.utc(2026, 5, 4, 9),
          'endUtc': DateTime.utc(2026, 5, 4, 10),
          'seconds': 3600,
          'kind': 'timer',
        },
      ],
      courseNames: const {},
      writtenAt: DateTime.utc(2026, 5, 6),
    );
    expect(file, contains('Неизвестный курс'));
  });
}
