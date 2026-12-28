import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';

import '../../../time_zones/session_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  useSessionStorage();
  final db = LocalDatabase.instance;

  test(
    'opening is durable, deduplicated by civil date and account scoped',
    () async {
      final uid = db.currentUid!;
      expect(await db.recordOpenedDay(uid, DateTime(2026, 12, 29, 23)), isTrue);
      expect(
        await db.recordOpenedDay(uid, DateTime.utc(2026, 12, 29, 1)),
        isFalse,
      );
      final pending = db.dirtyOpenedDays();
      expect(pending[20261229], greaterThan(0));

      await Storage.configureForUser('${uid}_other');
      expect(db.openedDays(), isEmpty);
      expect(await db.recordOpenedDay(uid, DateTime(2026, 12, 30)), isFalse);
      await db.mergeOpenedDays(uid, [20261230]);
      expect(db.openedDays(), isEmpty);

      await Storage.configureForUser(uid);
      expect(db.dirtyOpenedDays(), pending);
      expect(db.openedDays(), {20261229});
    },
  );

  test(
    'a pull and acknowledgement preserve the union and newer dates',
    () async {
      final uid = db.currentUid!;
      await db.recordOpenedDay(uid, DateTime(2026, 12, 29));
      final sent = db.dirtyOpenedDays();
      await db.recordOpenedDay(uid, DateTime(2026, 12, 30));
      await db.mergeOpenedDays(uid, [20261228, 20261229, 20260230]);
      expect(db.dirtyOpenedDays().keys, {20261229, 20261230});
      await db.acknowledgeOpenedDays(uid, sent);
      expect(db.dirtyOpenedDays().keys, {20261230});
      expect(db.openedDays(), {20261228, 20261229, 20261230});
    },
  );

  test('a long running streak keeps its dates across years', () async {
    final end = DateTime.utc(2027, 1, 1);
    final uid = db.currentUid!;
    await db.mergeOpenedDays(uid, [
      for (var back = 0; back < 800; back++)
        end.subtract(Duration(days: back)).dayNumber,
      20990101,
    ]);
    expect(calendarStreak(db.openedDays(), end), 800);
    expect(
      calendarStreak(db.openedDays(), end.subtract(const Duration(days: 1))),
      799,
    );
  });

  test('the longest streak survives a missed day', () {
    expect(longestStreak({}), 0);
    expect(
      longestStreak({20261230, 20261231, 20270101, 20270103, 20270104}),
      3,
    );
  });

  test('erasing the account removes opened days', () async {
    final uid = db.currentUid!;
    await db.recordOpenedDay(uid, DateTime(2026, 12, 29));
    await Storage.closeForSignOut();
    await Storage.eraseUser(uid);
    await Storage.configureForUser(uid);
    expect(db.openedDays(), isEmpty);
  });
}
