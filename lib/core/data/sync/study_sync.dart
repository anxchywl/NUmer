import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:numer_app/core/data/entities/entities.dart';
import 'package:numer_app/core/data/entities/grade_entities.dart';
import 'package:numer_app/core/data/letter_only_grades.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/sync/sync_parking.dart';

int timestampToMs(Object? value) {
  if (value is Timestamp) {
    return value.toDate().toUtc().millisecondsSinceEpoch;
  }
  if (value is DateTime) {
    return value.toUtc().millisecondsSinceEpoch;
  }
  if (value is int) {
    return value;
  }
  return 0;
}

Map<String, dynamic> courseToRemote(LocalCourse course) {
  return {
    'uid': course.uid,
    'name': course.name,
    'day': course.day,
    'start': course.start,
    'end': course.end,
    'colorValue': course.colorValue,
    'credits': course.credits,
    'expLevel': course.expLevel,
    'goalHours': course.goalHours,
    'totalMinutes': course.totalMinutes,
    'pomodoroLongBreakMinutes': course.pomodoroLongBreakMinutes,
    'sortOrder': course.sortOrder,
    'hiddenFromLeaderboard': course.hiddenFromLeaderboard,
    'code': course.code,
    'deleted': course.deleted,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}

Future<void> applyRemoteCourse(
  LocalDatabase db, {
  required String uid,
  required String id,
  required Map<String, dynamic> data,
}) async {
  final updatedAt = timestampToMs(data['updatedAt']);
  var course = db.getCourseById(id);
  if (course == null) {
    course = LocalCourse(
      id: id,
      uid: uid,
      name: data['name'] as String? ?? '',
      day: data['day'] as String? ?? '',
      start: data['start'] as String? ?? '',
      end: data['end'] as String? ?? '',
      colorValue: (data['colorValue'] as num?)?.toInt() ?? 0,
      credits: (data['credits'] as num?)?.toDouble(),
      expLevel: (data['expLevel'] as num?)?.toInt(),
      goalHours: (data['goalHours'] as num?)?.toDouble(),
      totalMinutes: (data['totalMinutes'] as num?)?.toInt() ?? 0,
      pomodoroLongBreakMinutes: (data['pomodoroLongBreakMinutes'] as num?)
          ?.toInt(),
      sortOrder: (data['sortOrder'] as num?)?.toInt(),
      hiddenFromLeaderboard: data['hiddenFromLeaderboard'] == true,
      code: data['code'] as String?,
      updatedAtMs: updatedAt,
      dirty: false,
      deleted: data['deleted'] == true,
    );
    await db.putCourse(course);
    await _mergeCourseMinutes(db, course);
    if (course.deleted) await _retireCourseGrade(db, id);
    return;
  }

  if (!await takesRemote(db, course, 'courses', updatedAt)) return;

  course
    ..name = data['name'] as String? ?? course.name
    ..day = data['day'] as String? ?? course.day
    ..start = data['start'] as String? ?? course.start
    ..end = data['end'] as String? ?? course.end
    ..colorValue = (data['colorValue'] as num?)?.toInt() ?? course.colorValue
    ..credits = (data['credits'] as num?)?.toDouble()
    ..expLevel = (data['expLevel'] as num?)?.toInt()
    ..goalHours = (data['goalHours'] as num?)?.toDouble()
    ..totalMinutes =
        (data['totalMinutes'] as num?)?.toInt() ?? course.totalMinutes
    ..sortOrder = (data['sortOrder'] as num?)?.toInt() ?? course.sortOrder
    ..hiddenFromLeaderboard = data['hiddenFromLeaderboard'] == true
    ..code = data['code'] as String?
    ..deleted = data['deleted'] == true
    ..updatedAtMs = updatedAt
    ..dirty = false;
  await course.save();
  await _mergeCourseMinutes(db, course);
  if (course.deleted) await _retireCourseGrade(db, id);
}

// a course missing from the map would enter it as 0 and push that back over the remote total
Future<void> _mergeCourseMinutes(LocalDatabase db, LocalCourse course) async {
  final minutes = db.getMeta(courseMinutesMetaKey);
  // without a map the minutes are read from the courses themselves
  if (minutes is! Map) return;
  await db.putMeta(courseMinutesMetaKey, {
    ...minutes,
    course.id: course.totalMinutes,
  });
}

// older builds delete a course without its grade, so the receiving device retires it
Future<void> _retireCourseGrade(LocalDatabase db, String courseId) async {
  final grade = db.getCourseGradeById(courseId);
  if (grade == null || grade.deleted) return;
  grade
    ..deleted = true
    ..dirty = true
    ..updatedAtMs = DateTime.now().toUtc().millisecondsSinceEpoch;
  await grade.save();
}

Map<String, dynamic> courseGradeToRemote(LocalCourseGrade grade) {
  // writes merge, so a field left out keeps what the server has
  final keepsRemoteMarks =
      grade.assignments.isEmpty &&
      LetterOnlyGrades.contains(LocalDatabase.instance, grade.id);
  return {
    'uid': grade.uid,
    'semesterId': grade.semesterId,
    if (!keepsRemoteMarks || grade.gradeLetter != null) ...{
      'gradeLetter': grade.gradeLetter,
      'chosenLetter': grade.chosenLetter,
    },
    if (!keepsRemoteMarks)
      'assignments': [
        for (final a in grade.assignments)
          {
            'id': a.id,
            'name': a.name,
            'weight': a.weight,
            'maximumScore': a.maximumScore,
            'earnedScore': a.earnedScore,
          },
      ],
    'deleted': grade.deleted,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}

Map<String, dynamic> semesterToRemote(LocalSemester semester) {
  return {
    'uid': semester.uid,
    'name': semester.name,
    'position': semester.position,
    'deleted': semester.deleted,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}

Future<void> applyRemoteCourseGrade(
  LocalDatabase db, {
  required String uid,
  required String id,
  required Map<String, dynamic> data,
}) async {
  final updatedAt = timestampToMs(data['updatedAt']);
  final grade = db.getCourseGradeById(id);
  if (grade == null) {
    await db.putCourseGrade(
      LocalCourseGrade(
        id: id,
        uid: uid,
        updatedAtMs: updatedAt,
        semesterId: data['semesterId'] as String? ?? '',
        gradeLetter: data['gradeLetter'] as String?,
        chosenLetter: data['chosenLetter'] as String?,
        assignments: _assignmentsFromRemote(data['assignments']),
        dirty: false,
        deleted: data['deleted'] == true,
      ),
    );
    return;
  }

  final isLetterOnly = LetterOnlyGrades.contains(db, id);
  if (!await takesRemote(db, grade, 'courseGrades', updatedAt)) {
    if (!isLetterOnly || data['deleted'] == true) return;
    // the letter stays, it only never knew the marked work
    if (grade.assignments.isEmpty) {
      grade
        ..semesterId = data['semesterId'] as String? ?? grade.semesterId
        ..chosenLetter = grade.gradeLetter == null
            ? data['chosenLetter'] as String?
            : grade.chosenLetter
        ..gradeLetter = grade.gradeLetter ?? data['gradeLetter'] as String?
        ..assignments = _assignmentsFromRemote(data['assignments']);
      await grade.save();
    }
    await LetterOnlyGrades.remove(db, id);
    return;
  }
  if (isLetterOnly) await LetterOnlyGrades.remove(db, id);

  grade
    ..semesterId = data['semesterId'] as String? ?? grade.semesterId
    ..gradeLetter = data['gradeLetter'] as String?
    ..chosenLetter = data['chosenLetter'] as String?
    ..assignments = _assignmentsFromRemote(data['assignments'])
    ..deleted = data['deleted'] == true
    ..updatedAtMs = updatedAt
    ..dirty = false;
  await grade.save();
}

Future<void> applyRemoteSemester(
  LocalDatabase db, {
  required String uid,
  required String id,
  required Map<String, dynamic> data,
}) async {
  final updatedAt = timestampToMs(data['updatedAt']);
  final semester = db.getSemesterById(id);
  if (semester == null) {
    await db.putSemester(
      LocalSemester(
        id: id,
        uid: uid,
        updatedAtMs: updatedAt,
        name: data['name'] as String? ?? '',
        position: (data['position'] as num?)?.toInt() ?? 0,
        dirty: false,
        deleted: data['deleted'] == true,
      ),
    );
    return;
  }

  if (!await takesRemote(db, semester, 'semesters', updatedAt)) return;

  semester
    ..name = data['name'] as String? ?? semester.name
    ..position = (data['position'] as num?)?.toInt() ?? semester.position
    ..deleted = data['deleted'] == true
    ..updatedAtMs = updatedAt
    ..dirty = false;
  await semester.save();
}

// unsynced local edits win, a time from the device clock cannot be ordered against the server's
Future<bool> takesRemote(
  LocalDatabase db,
  SyncEntity local,
  String collection,
  int remoteUpdatedAtMs,
) async {
  if (!local.dirty) return true;
  if (await ParkedWrites.healedByRemote(db, local, remoteUpdatedAtMs)) {
    return true;
  }
  if (remoteUpdatedAtMs > local.updatedAtMs) {
    await logLocalWins(db, local, collection, remoteUpdatedAtMs);
  }
  return false;
}

Future<void> logLocalWins(
  LocalDatabase db,
  SyncEntity local,
  String collection,
  int remoteUpdatedAtMs,
) => db.logConflict(
  collection: collection,
  entityId: local.id,
  localUpdatedAtMs: local.updatedAtMs,
  remoteUpdatedAtMs: remoteUpdatedAtMs,
  resolvedWithRemote: false,
);

List<LocalAssignment> _assignmentsFromRemote(Object? value) {
  if (value is! List) return [];
  return [for (final entry in value) ?_assignmentFromRemote(entry)];
}

LocalAssignment? _assignmentFromRemote(Object? entry) {
  if (entry is! Map) return null;
  final id = entry['id'];
  final name = entry['name'];
  final weight = entry['weight'];
  final maximumScore = entry['maximumScore'];
  if (id is! String || name is! String) return null;
  if (weight is! num || maximumScore is! num) return null;
  final earned = entry['earnedScore'];
  return LocalAssignment(
    id: id,
    name: name,
    weight: weight.toDouble(),
    maximumScore: maximumScore.toDouble(),
    earnedScore: earned is num ? earned.toDouble() : null,
  );
}
