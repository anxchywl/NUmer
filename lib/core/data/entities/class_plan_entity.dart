import 'package:hive/hive.dart';

import 'entities.dart';

// the classes chosen for one term of the university, its id is that of the term
@HiveType(typeId: 22)
class LocalClassPlan extends HiveObject with SyncEntity {
  LocalClassPlan({
    required this.id,
    required this.uid,
    required this.updatedAtMs,
    required this.picksJson,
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
  String picksJson;
}

class LocalClassPlanAdapter extends TypeAdapter<LocalClassPlan> {
  @override
  final int typeId = 22;

  @override
  LocalClassPlan read(BinaryReader reader) => LocalClassPlan(
    id: reader.read() as String,
    uid: reader.read() as String,
    updatedAtMs: reader.read() as int,
    dirty: reader.read() as bool,
    deleted: reader.read() as bool,
    picksJson: reader.read() as String,
  );

  @override
  void write(BinaryWriter writer, LocalClassPlan obj) {
    writer
      ..write(obj.id)
      ..write(obj.uid)
      ..write(obj.updatedAtMs)
      ..write(obj.dirty)
      ..write(obj.deleted)
      ..write(obj.picksJson);
  }
}
