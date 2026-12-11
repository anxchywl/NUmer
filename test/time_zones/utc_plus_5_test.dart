import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage.dart';

import 'session_storage.dart';
import 'zone.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('local days at UTC+5', () {
    useSessionStorage();

    test('study after midnight counts for the new local day', () async {
      await study(DateTime(2026, 3, 10, 0, 30));

      final series = await Storage.dailySeries(DateTime(2026, 3, 9), 2);

      expect(series, [
        <String, int>{},
        {'math': 1800},
      ]);
    });

    test('a session over local midnight is split at local midnight', () async {
      await study(DateTime(2026, 3, 9, 23, 40), minutes: 60);

      final series = await Storage.dailySeries(DateTime(2026, 3, 9), 2);

      expect(series, [
        {'math': 1200},
        {'math': 2400},
      ]);
    });

    test('daily totals keep the early hours of the first day', () async {
      await study(DateTime(2026, 3, 1, 0, 30));
      await study(DateTime(2026, 3, 31, 23, 15));
      await study(DateTime(2026, 4, 1, 0, 30));

      final totals = await Storage.getDailyTotals(
        DateTime(2026, 3, 1),
        DateTime(2026, 3, 31, 23, 59, 59),
      );

      expect(totals, {DateTime(2026, 3, 1): 30, DateTime(2026, 3, 31): 30});
    });
  }, skip: skipUnlessOffsets(5, 5));
}
