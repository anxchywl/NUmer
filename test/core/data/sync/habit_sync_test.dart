import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
// ignore: implementation_imports
import 'package:hive/src/binary/binary_reader_impl.dart';
// ignore: implementation_imports
import 'package:hive/src/binary/binary_writer_impl.dart';
// ignore: implementation_imports
import 'package:hive/src/registry/type_registry_impl.dart';
import 'package:numer_app/core/data/sync/habit_remote.dart';
import 'package:numer_app/core/data/sync/habit_sync.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/entities/entities.dart';

import '../../../features/habits/habit_storage.dart';

LocalHabit _habit({int? endDateMs, String rulesJson = ''}) => LocalHabit(
  id: 'h',
  uid: 'u',
  updatedAtMs: 1,
  name: 'Read',
  colorValue: 0,
  iconCodePoint: 0,
  category: 'Study',
  typeIndex: 0,
  targetValue: 1,
  comparatorIndex: 0,
  frequencyTypeIndex: 0,
  weekDays: [],
  intervalDays: 0,
  startDateMs: 0,
  endDateMs: endDateMs,
  totalCompletions: 0,
  currentStreak: 0,
  longestStreak: 0,
  sortOrder: 0,
  last7Json: '{}',
  archived: false,
  createdAtMs: 0,
  connectedCourseIds: [],
  rulesJson: rulesJson,
  dirty: false,
);

// what versions before 32 fields wrote
class _OldWriter implements BinaryWriter {
  _OldWriter(this.to);

  final BinaryWriter to;
  int _left = 32;

  @override
  void write<T>(T value, {bool writeTypeId = true}) {
    if (_left-- > 0) to.write(value, writeTypeId: writeTypeId);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  useHabitStorage();

  test('a cleared end date and goal reach the server', () {
    final sent = habitToRemote(_habit(), {});
    for (final key in ['ed', 'fg', 'fp']) {
      expect(sent, containsPair(key, null));
    }
    expect(sent['ru'], isEmpty);
    expect(sent.containsKey('rs'), isFalse);
  });

  test('another device gets the rules and a cleared end', () async {
    const rules = '[{"until":"2026-01-01","t":0,"tv":1.0,"fq":0}]';
    final sent = habitToRemote(_habit(rulesJson: rules), {})
      ..['updatedAt'] = Timestamp.fromMillisecondsSinceEpoch(9);
    final db = LocalDatabase.instance;
    await db.putHabit(_habit(endDateMs: 5));

    await applyRemoteHabit(
      db,
      uid: 'u',
      id: 'h',
      data: {...sent, 'endDate': Timestamp.fromMillisecondsSinceEpoch(5)},
    );

    expect(db.getHabitById('h')!.endDateMs, isNull);
    expect(db.getHabitById('h')!.rulesJson, rules);
  });

  test('a habit stored before rules were kept still opens', () {
    final registry = TypeRegistryImpl();
    final old = BinaryWriterImpl(registry);
    LocalHabitAdapter().write(_OldWriter(old), _habit(rulesJson: 'x'));
    final read = LocalHabitAdapter().read(
      BinaryReaderImpl(old.toBytes(), registry),
    );
    expect(read.name, 'Read');
    expect(read.rulesJson, isEmpty);
    expect(read.syncedJson, isNull);
    expect(read.datesJson, isEmpty);
  });
}
