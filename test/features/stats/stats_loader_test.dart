import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/features/stats/data/stats_loader.dart';
import 'package:numer_app/features/stats/models/stats_models.dart';
import 'package:numer_app/features/stats/stats_labels.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../../time_zones/session_storage.dart';

// a wednesday
final _now = DateTime(2026, 6, 17, 14);

Future<void> _study(DateTime start, int minutes, [String course = 'a']) =>
    Storage.addSession(
      courseId: course,
      startLocal: start,
      endLocal: start.add(Duration(minutes: minutes)),
    );

Future<StatsPeriod> _load(Range range, {int shift = 0, DateTime? now}) =>
    loadStats(
      range: range,
      shift: shift,
      weekStart: WeekStart.monday,
      includes: const {'a', 'b'}.contains,
      now: now ?? _now,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  useSessionStorage();
  final l10n = lookupAppLocalizations(const Locale('en'));
  setUpAll(() => initializeDateFormatting('en'));

  test('a running week, compared with the same time last week', () async {
    await _study(DateTime(2026, 6, 15, 10), 60);
    await _study(DateTime(2026, 6, 16, 10), 90, 'b');
    await _study(DateTime(2026, 6, 16, 12), 30, 'deleted');
    await _study(DateTime(2026, 6, 10, 10), 40);
    // later in last week than now
    await _study(DateTime(2026, 6, 10, 15), 100);

    final week = await _load(Range.week);

    expect(
      [for (final bar in week.bars) bar.seconds ~/ 60],
      [
        60, 90, 0, 0, 0, 0, 0, //
      ],
    );
    expect(week.byCourse, {'a': 3600, 'b': 5400});
    expect(week.previous, 40 * 60);
    expect(
      comparison(l10n, week),
      'Up 1\u00a0h\u00a050\u00a0min on this time last week',
    );
  });

  test('a past week is compared whole', () async {
    await _study(DateTime(2026, 6, 3, 10), 30);
    await _study(DateTime(2026, 6, 12, 10), 70);

    final week = await _load(Range.week, shift: -1);

    expect((week.total, week.previous), (4200, 1800));
    expect(periodTitle(l10n, week), '8 - 14 Jun');
  });

  test('a month has a bar a day and a year one a month', () async {
    await _study(DateTime(2026, 6, 1, 10), 60);
    await _study(DateTime(2026, 2, 5, 10), 120);

    final month = await _load(Range.month);
    final year = await _load(Range.year);

    expect(month.bars, hasLength(30));
    expect(month.total, 3600);
    expect(year.bars, hasLength(12));
    expect(year.bars[1].seconds, 7200);
    expect(year.total, 10800);
    expect(year.bars[5].byCourse, {'a': 3600});
  });

  test(
    'the last days of a long month compare with a whole short one',
    () async {
      await _study(DateTime(2026, 2, 28, 22), 60);

      final month = await _load(Range.month, now: DateTime(2026, 3, 31, 9));

      expect(month.previous, 3600);
    },
  );

  test('a first and an empty week', () async {
    final empty = await _load(Range.week);
    expect(comparison(l10n, empty), isNull);

    await _study(DateTime(2026, 6, 15, 10), 60);
    final first = await _load(Range.week);
    expect(first.isFirst, isTrue);
    expect(comparison(l10n, first), isNull);
  });

  test('the way back to a day counts whole periods', () {
    int to(DateTime day, Range range, [WeekStart start = WeekStart.monday]) =>
        shiftTo(day, _now, range, start);

    expect(to(_now, Range.week), 0);
    expect(to(DateTime(2026, 6, 15), Range.week), 0);
    expect(to(DateTime(2026, 6, 14), Range.week), -1);
    expect(to(DateTime(2026, 6, 14), Range.week, WeekStart.sunday), 0);
    expect(to(DateTime(2025, 12, 31), Range.month), -6);
    expect(to(DateTime(2025, 12, 31), Range.year), -1);
    expect(to(DateTime(2027), Range.year), 0);
  });
}
