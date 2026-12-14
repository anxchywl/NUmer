import 'package:hive/hive.dart';

import 'entities.dart';

// a category the user made for habits
@HiveType(typeId: 21)
class LocalHabitCategory extends HiveObject with SyncEntity {
  LocalHabitCategory({
    required this.id,
    required this.uid,
    required this.updatedAtMs,
    required this.name,
    required this.colorValue,
    required this.iconCodePoint,
    required this.createdAtMs,
    this.dirty = true,
    this.deleted = false,
  });

  @override
  @HiveField(0)
  String id;

  @override
  @HiveField(1)
  String uid;

  @override
  @HiveField(2)
  int updatedAtMs;

  @override
  @HiveField(3)
  bool dirty;

  @override
  @HiveField(4)
  bool deleted;

  @HiveField(5)
  String name;

  @HiveField(6)
  int colorValue;

  @HiveField(7)
  int iconCodePoint;

  @HiveField(8)
  int createdAtMs;
}

class LocalHabitCategoryAdapter extends TypeAdapter<LocalHabitCategory> {
  @override
  final int typeId = 21;

  @override
  LocalHabitCategory read(BinaryReader reader) {
    return LocalHabitCategory(
      id: reader.read() as String,
      uid: reader.read() as String,
      updatedAtMs: reader.read() as int,
      dirty: reader.read() as bool,
      deleted: reader.read() as bool,
      name: reader.read() as String,
      colorValue: reader.read() as int,
      iconCodePoint: reader.read() as int,
      createdAtMs: reader.read() as int,
    );
  }

  @override
  void write(BinaryWriter writer, LocalHabitCategory obj) {
    writer
      ..write(obj.id)
      ..write(obj.uid)
      ..write(obj.updatedAtMs)
      ..write(obj.dirty)
      ..write(obj.deleted)
      ..write(obj.name)
      ..write(obj.colorValue)
      ..write(obj.iconCodePoint)
      ..write(obj.createdAtMs);
  }
}
