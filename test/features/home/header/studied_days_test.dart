import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/features/home/header/studied_days.dart';

class _Session implements LocalSession {
  _Session(DateTime at) : startUtcMs = at.millisecondsSinceEpoch;

  @override
  final int startUtcMs;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final today = DateTime(2026, 3, 10);

  List<int> studied(List<DateTime> starts) {
    final mask = studiedDaysMask(starts.map(_Session.new), today);
    return [
      for (var back = 0; back < studiedDaysShown; back++)
        if (studiedDaysAgo(mask, back)) back,
    ];
  }

  test('days are counted from local midnight to midnight', () {
    expect(studied([DateTime(2026, 3, 10)]), [0]);
    expect(studied([DateTime(2026, 3, 9, 23, 59)]), [1]);
    expect(studied([DateTime(2026, 3, 4), DateTime(2026, 3, 4, 12)]), [6]);
  });

  test('days outside the week are left out', () {
    expect(studied([DateTime(2026, 3, 3, 23, 59), DateTime(2026, 3, 11)]), []);
  });
}
