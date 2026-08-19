import 'package:hive/hive.dart';

export 'course_entity.dart';
export 'habit_entities.dart';
export 'user_entity.dart';

mixin SyncEntity {
  String get id;
  set id(String value);

  String get uid;
  set uid(String value);

  int get updatedAtMs;
  set updatedAtMs(int value);

  bool get dirty;
  set dirty(bool value);

  bool get deleted;
  set deleted(bool value);
}

@HiveType(typeId: 12)
class LocalSession extends HiveObject with SyncEntity {
  LocalSession({
    required this.id,
    required this.uid,
    required this.courseId,
    required this.startUtcMs,
    required this.endUtcMs,
    required this.seconds,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.kind,
    this.notes,
    this.dirty = true,
    this.deleted = false,
  });

  @override
  @HiveField(0)
  String id;

  @override
  @HiveField(1)
  String uid;

  @HiveField(2)
  String courseId;

  @HiveField(3)
  int startUtcMs;

  @HiveField(4)
  int endUtcMs;

  @HiveField(5)
  int seconds;

  @HiveField(6)
  String? kind;

  @HiveField(7)
  int createdAtMs;

  @override
  @HiveField(8)
  int updatedAtMs;

  @override
  @HiveField(9)
  bool dirty;

  @override
  @HiveField(10)
  bool deleted;

  @HiveField(11)
  String? notes;
}

@HiveType(typeId: 13)
class LocalGoal extends HiveObject with SyncEntity {
  LocalGoal({
    required this.id,
    required this.uid,
    required this.updatedAtMs,
    this.hours,
    this.dirty = true,
    this.deleted = false,
  });

  @override
  @HiveField(0)
  String id;

  @override
  @HiveField(1)
  String uid;

  @HiveField(2)
  double? hours;

  @override
  @HiveField(3)
  int updatedAtMs;

  @override
  @HiveField(4)
  bool dirty;

  @override
  @HiveField(5)
  bool deleted;
}

@HiveType(typeId: 14)
class SyncStateEntry extends HiveObject {
  SyncStateEntry({
    required this.collection,
    this.lastPullMs = 0,
    this.lastPushMs = 0,
  });

  @HiveField(0)
  String collection;

  @HiveField(1)
  int lastPullMs;

  @HiveField(2)
  int lastPushMs;
}

@HiveType(typeId: 15)
class LocalConflict extends HiveObject {
  LocalConflict({
    required this.collection,
    required this.entityId,
    required this.localUpdatedAtMs,
    required this.remoteUpdatedAtMs,
    required this.resolvedWithRemote,
    required this.timestampMs,
  });

  @HiveField(0)
  String collection;

  @HiveField(1)
  String entityId;

  @HiveField(2)
  int localUpdatedAtMs;

  @HiveField(3)
  int remoteUpdatedAtMs;

  @HiveField(4)
  bool resolvedWithRemote;

  @HiveField(5)
  int timestampMs;
}

class LocalSessionAdapter extends TypeAdapter<LocalSession> {
  @override
  final int typeId = 12;

  @override
  LocalSession read(BinaryReader reader) {
    return LocalSession(
      id: reader.read() as String,
      uid: reader.read() as String,
      courseId: reader.read() as String,
      startUtcMs: reader.read() as int,
      endUtcMs: reader.read() as int,
      seconds: reader.read() as int,
      createdAtMs: reader.read() as int,
      updatedAtMs: reader.read() as int,
      kind: reader.read() as String?,
      dirty: reader.read() as bool,
      deleted: reader.read() as bool,
      notes: reader.availableBytes > 0 ? reader.read() as String? : null,
    );
  }

  @override
  void write(BinaryWriter writer, LocalSession obj) {
    writer
      ..write(obj.id)
      ..write(obj.uid)
      ..write(obj.courseId)
      ..write(obj.startUtcMs)
      ..write(obj.endUtcMs)
      ..write(obj.seconds)
      ..write(obj.createdAtMs)
      ..write(obj.updatedAtMs)
      ..write(obj.kind)
      ..write(obj.dirty)
      ..write(obj.deleted)
      ..write(obj.notes);
  }
}

class LocalGoalAdapter extends TypeAdapter<LocalGoal> {
  @override
  final int typeId = 13;

  @override
  LocalGoal read(BinaryReader reader) {
    return LocalGoal(
      id: reader.read() as String,
      uid: reader.read() as String,
      updatedAtMs: reader.read() as int,
      hours: reader.read() as double?,
      dirty: reader.read() as bool,
      deleted: reader.read() as bool,
    );
  }

  @override
  void write(BinaryWriter writer, LocalGoal obj) {
    writer
      ..write(obj.id)
      ..write(obj.uid)
      ..write(obj.updatedAtMs)
      ..write(obj.hours)
      ..write(obj.dirty)
      ..write(obj.deleted);
  }
}

class SyncStateEntryAdapter extends TypeAdapter<SyncStateEntry> {
  @override
  final int typeId = 14;

  @override
  SyncStateEntry read(BinaryReader reader) {
    return SyncStateEntry(
      collection: reader.read() as String,
      lastPullMs: reader.read() as int,
      lastPushMs: reader.read() as int,
    );
  }

  @override
  void write(BinaryWriter writer, SyncStateEntry obj) {
    writer
      ..write(obj.collection)
      ..write(obj.lastPullMs)
      ..write(obj.lastPushMs);
  }
}

class LocalConflictAdapter extends TypeAdapter<LocalConflict> {
  @override
  final int typeId = 15;

  @override
  LocalConflict read(BinaryReader reader) {
    return LocalConflict(
      collection: reader.read() as String,
      entityId: reader.read() as String,
      localUpdatedAtMs: reader.read() as int,
      remoteUpdatedAtMs: reader.read() as int,
      resolvedWithRemote: reader.read() as bool,
      timestampMs: reader.read() as int,
    );
  }

  @override
  void write(BinaryWriter writer, LocalConflict obj) {
    writer
      ..write(obj.collection)
      ..write(obj.entityId)
      ..write(obj.localUpdatedAtMs)
      ..write(obj.remoteUpdatedAtMs)
      ..write(obj.resolvedWithRemote)
      ..write(obj.timestampMs);
  }
}
