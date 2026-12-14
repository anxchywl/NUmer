import 'dart:typed_data';

import 'package:hive/hive.dart';

import 'entities.dart';

@HiveType(typeId: 10)
class LocalUserDoc extends HiveObject with SyncEntity {
  LocalUserDoc({
    required this.id,
    required this.uid,
    required this.updatedAtMs,
    this.dirty = true,
    this.deleted = false,
    this.profileName,
    this.profileGoal,
    this.major,
    this.avatarIndex,
    this.avatarImage,
    this.themeMode,
    this.weekStart = 'monday',
    this.progressView = 'week',
    this.homeSummaryRange = 'today',
    this.activeSessionDeviceId,
    this.activeSessionUpdatedAtMs,
    this.pendingCoursePrompt = false,
    this.quickNotesEnabled = true,
    this.avatarColorValue,
    this.profileComplete = false,
    this.profileContact,
    this.allowNudges = true,
    this.eisenhowerMatrixEnabled = false,
    this.sessionNotificationsEnabled = true,
    this.onboardingCompleted = false,
    this.bootstrapVersion,
    this.termsVersion,
    this.termsAcceptedAtMs,
    this.language,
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
  String? profileName;

  @HiveField(6)
  String? profileGoal;

  @HiveField(7)
  String? major;

  @HiveField(8)
  int? avatarIndex;

  @HiveField(9)
  Uint8List? avatarImage;

  @HiveField(10)
  String? themeMode;

  @HiveField(11)
  String weekStart;

  @HiveField(12)
  String progressView;

  @HiveField(13)
  String homeSummaryRange;

  @HiveField(14)
  String? activeSessionDeviceId;

  @HiveField(15)
  int? activeSessionUpdatedAtMs;

  @HiveField(16)
  bool pendingCoursePrompt;

  @HiveField(17)
  bool quickNotesEnabled;

  @HiveField(18)
  int? avatarColorValue;

  @HiveField(19)
  bool profileComplete = false;

  @HiveField(20)
  String? profileContact;

  @HiveField(21)
  bool allowNudges;

  @HiveField(22)
  bool eisenhowerMatrixEnabled;

  @HiveField(23)
  bool onboardingCompleted;

  @HiveField(24)
  int? bootstrapVersion;

  @HiveField(25)
  bool sessionNotificationsEnabled;

  @HiveField(26)
  int? termsVersion;

  @HiveField(27)
  int? termsAcceptedAtMs;

  // of the app on this phone, never taken from the server
  @HiveField(28)
  String? language;
}

class LocalUserDocAdapter extends TypeAdapter<LocalUserDoc> {
  @override
  final int typeId = 10;

  @override
  LocalUserDoc read(BinaryReader reader) {
    return LocalUserDoc(
      id: reader.read() as String,
      uid: reader.read() as String,
      updatedAtMs: reader.read() as int,
      dirty: reader.read() as bool,
      deleted: reader.read() as bool,
      profileName: reader.read() as String?,
      profileGoal: reader.read() as String?,
      major: reader.read() as String?,
      avatarIndex: reader.read() as int?,
      avatarImage: reader.read() as Uint8List?,
      themeMode: reader.read() as String?,
      weekStart: reader.read() as String,
      progressView: reader.read() as String,
      homeSummaryRange: reader.read() as String,
      activeSessionDeviceId: reader.read() as String?,
      activeSessionUpdatedAtMs: reader.read() as int?,
      pendingCoursePrompt: reader.read() as bool,
      quickNotesEnabled:
          (reader.availableBytes > 0 ? reader.read() : true) as bool,
      avatarColorValue:
          (reader.availableBytes > 0 ? reader.read() : null) as int?,
      profileComplete:
          (reader.availableBytes > 0 ? reader.read() : false) as bool,
      profileContact:
          (reader.availableBytes > 0 ? reader.read() : null) as String?,
      allowNudges: (reader.availableBytes > 0 ? reader.read() : true) as bool,
      eisenhowerMatrixEnabled:
          (reader.availableBytes > 0 ? (reader.read() ?? false) : false)
              as bool,
      onboardingCompleted:
          (reader.availableBytes > 0 ? (reader.read() ?? false) : false)
              as bool,
      bootstrapVersion:
          (reader.availableBytes > 0 ? reader.read() : null) as int?,
      sessionNotificationsEnabled:
          (reader.availableBytes > 0 ? (reader.read() ?? true) : true) as bool,
      termsVersion: (reader.availableBytes > 0 ? reader.read() : null) as int?,
      termsAcceptedAtMs:
          (reader.availableBytes > 0 ? reader.read() : null) as int?,
      language: (reader.availableBytes > 0 ? reader.read() : null) as String?,
    );
  }

  @override
  void write(BinaryWriter writer, LocalUserDoc obj) {
    writer
      ..write(obj.id)
      ..write(obj.uid)
      ..write(obj.updatedAtMs)
      ..write(obj.dirty)
      ..write(obj.deleted)
      ..write(obj.profileName)
      ..write(obj.profileGoal)
      ..write(obj.major)
      ..write(obj.avatarIndex)
      ..write(obj.avatarImage)
      ..write(obj.themeMode)
      ..write(obj.weekStart)
      ..write(obj.progressView)
      ..write(obj.homeSummaryRange)
      ..write(obj.activeSessionDeviceId)
      ..write(obj.activeSessionUpdatedAtMs)
      ..write(obj.pendingCoursePrompt)
      ..write(obj.quickNotesEnabled)
      ..write(obj.avatarColorValue)
      ..write(obj.profileComplete)
      ..write(obj.profileContact)
      ..write(obj.allowNudges)
      ..write(obj.eisenhowerMatrixEnabled)
      ..write(obj.onboardingCompleted)
      ..write(obj.bootstrapVersion)
      ..write(obj.sessionNotificationsEnabled)
      ..write(obj.termsVersion)
      ..write(obj.termsAcceptedAtMs)
      ..write(obj.language);
  }
}
