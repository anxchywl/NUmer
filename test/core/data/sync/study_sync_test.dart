import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/entities/grade_entities.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/study_sync.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';
import 'package:numer_app/features/auth/data/local_user_data.dart';

// offline at start, so start makes no remote reads and pushDirty still runs
class _FakeConnectivity implements Connectivity {
  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => [
    ConnectivityResult.none,
  ];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      const Stream.empty();
}

// ignore: subtype_of_sealed_class
class _FakeDocument implements DocumentReference<Map<String, dynamic>> {
  _FakeDocument(this.path);

  @override
  final String path;

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) =>
      _FakeCollection('$path/$collectionPath');

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async {}

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeCollection implements CollectionReference<Map<String, dynamic>> {
  _FakeCollection(this.path);

  @override
  final String path;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? id]) =>
      _FakeDocument('$path/$id');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ignore: subtype_of_sealed_class
class _FakeBatch implements WriteBatch {
  _FakeBatch(this.sets, {required this.fails});

  final Map<String, Map<String, dynamic>> sets;
  final bool fails;

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) {
    sets[document.path] = data as Map<String, dynamic>;
  }

  @override
  Future<void> commit() async {
    if (fails) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFirestore implements FirebaseFirestore {
  _FakeFirestore({this.failCommits = false});

  final bool failCommits;
  final sets = <String, Map<String, dynamic>>{};

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) =>
      _FakeCollection(collectionPath);

  @override
  WriteBatch batch() => _FakeBatch(sets, fails: failCommits);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;
  var userCount = 0;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('study_sync');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => directory.path,
        );
  });

  setUp(() => Storage.configureForUser('user${userCount++}'));

  tearDownAll(() async {
    await Storage.closeForSignOut();
    await directory.delete(recursive: true);
  });

  LocalDatabase db() => LocalDatabase.instance;
  Timestamp at(int ms) => Timestamp.fromMillisecondsSinceEpoch(ms);

  LocalAssignment assignment(String id) => LocalAssignment(
    id: id,
    name: 'quiz $id',
    weight: 0.25,
    maximumScore: 10,
    earnedScore: 7.5,
  );

  LocalCourseGrade grade({
    int updatedAtMs = 1000,
    bool dirty = true,
    bool deleted = false,
  }) => LocalCourseGrade(
    id: 'c1',
    uid: 'u',
    updatedAtMs: updatedAtMs,
    semesterId: 's1',
    gradeLetter: 'A-',
    assignments: [assignment('a1'), assignment('a2')],
    dirty: dirty,
    deleted: deleted,
  );

  LocalSemester semester({int updatedAtMs = 1000, bool dirty = true}) =>
      LocalSemester(
        id: 's1',
        uid: 'u',
        updatedAtMs: updatedAtMs,
        name: 'Fall 2026',
        position: 2,
        dirty: dirty,
      );

  Map<String, dynamic> remoteGrade(int ms, {bool deleted = false}) => {
    'uid': 'u',
    'semesterId': 's2',
    'gradeLetter': 'B+',
    'assignments': [
      {
        'id': 'r1',
        'name': 'final',
        'weight': 1,
        'maximumScore': 100,
        'earnedScore': 88,
      },
    ],
    'deleted': deleted,
    'updatedAt': at(ms),
  };

  Map<String, dynamic> remoteSemester(int ms, {bool deleted = false}) => {
    'uid': 'u',
    'name': 'Spring 2027',
    'position': 3,
    'deleted': deleted,
    'updatedAt': at(ms),
  };

  Future<void> applyGrade(Map<String, dynamic> data) =>
      applyRemoteCourseGrade(db(), uid: 'u', id: 'c1', data: data);

  Future<void> applySemester(Map<String, dynamic> data) =>
      applyRemoteSemester(db(), uid: 'u', id: 's1', data: data);

  test('courseGradeToRemote sends every field', () {
    final remote = courseGradeToRemote(grade());

    expect(remote['uid'], 'u');
    expect(remote['semesterId'], 's1');
    expect(remote['gradeLetter'], 'A-');
    expect(remote['deleted'], isFalse);
    expect(remote['assignments'], [
      for (final id in ['a1', 'a2'])
        {
          'id': id,
          'name': 'quiz $id',
          'weight': 0.25,
          'maximumScore': 10.0,
          'earnedScore': 7.5,
        },
    ]);
    expect(remote['updatedAt'], FieldValue.serverTimestamp());
  });

  test('a chosen letter is known on the other device', () async {
    final remote = courseGradeToRemote(grade()..chosenLetter = 'A-');
    expect(remote['chosenLetter'], 'A-');
    await applyGrade({...remote, 'updatedAt': at(2000)});
    expect(db().getCourseGradeById('c1')!.chosenLetter, 'A-');

    // a version that does not know the field changes only the letter
    await applyGrade({...remote, 'gradeLetter': 'B', 'updatedAt': at(3000)});
    final local = db().getCourseGradeById('c1')!;
    expect((local.gradeLetter, local.chosenLetter), ('B', 'A-'));
  });

  test('semesterToRemote sends every field', () {
    final remote = semesterToRemote(semester());

    expect(remote, {
      'uid': 'u',
      'name': 'Fall 2026',
      'position': 2,
      'deleted': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  });

  Future<_FakeFirestore> pushRecords({
    List<LocalCourseGrade> grades = const [],
    List<LocalSemester> semesters = const [],
    bool failCommits = false,
  }) async {
    final firestore = _FakeFirestore(failCommits: failCommits);
    final service = SyncService(
      firestore: firestore,
      connectivity: _FakeConnectivity(),
      database: db(),
    );
    // the uid of setUp, so every push starts from empty boxes
    await service.start(uid: db().currentUid!, deviceId: 'd');
    for (final g in grades) {
      await db().putCourseGrade(g);
    }
    for (final s in semesters) {
      await db().putSemester(s);
    }
    try {
      await service.pushDirty();
    } finally {
      await service.stop();
    }
    return firestore;
  }

  Future<_FakeFirestore> push(LocalCourseGrade dirty) =>
      pushRecords(grades: [dirty]);

  test('a failed commit leaves grades and semesters dirty', () async {
    final pushing = pushRecords(
      grades: [grade(updatedAtMs: 1000)],
      semesters: [semester(updatedAtMs: 1000)],
      failCommits: true,
    );

    await expectLater(pushing, throwsA(isA<FirebaseException>()));
    final local = db().getCourseGradeById('c1')!;
    expect(local.dirty, isTrue);
    expect(local.updatedAtMs, 1000);
    expect(db().getSemesterById('s1')!.dirty, isTrue);
    expect(hasUnsyncedChanges(db()), isTrue);
  });

  test('pushDirty writes a dirty grade and leaves it clean', () async {
    final firestore = await push(grade());

    expect(firestore.sets.keys, ['users/${db().currentUid}/courseGrades/c1']);
    expect(
      firestore
          .sets['users/${db().currentUid}/courseGrades/c1']!['gradeLetter'],
      'A-',
    );
    expect(db().getCourseGradeById('c1')!.dirty, isFalse);
  });

  test('a locally deleted grade is pushed as deleted', () async {
    final firestore = await push(grade(deleted: true));

    expect(
      firestore.sets['users/${db().currentUid}/courseGrades/c1']!['deleted'],
      isTrue,
    );
  });

  test('a remote grade creates a clean local record', () async {
    await applyGrade(remoteGrade(2000));

    final local = db().getCourseGradeById('c1')!;
    expect(local.dirty, isFalse);
    expect(local.semesterId, 's2');
    expect(local.updatedAtMs, 2000);
  });

  test('a newer remote grade replaces a clean local one', () async {
    await db().putCourseGrade(grade(dirty: false));

    await applyGrade(remoteGrade(2000));

    final local = db().getCourseGradeById('c1')!;
    expect(local.semesterId, 's2');
    expect(local.gradeLetter, 'B+');
    expect(local.assignments.single.id, 'r1');
    expect(local.assignments.single.earnedScore, 88.0);
    expect(local.updatedAtMs, 2000);
    expect(local.dirty, isFalse);
  });

  test('a dirty local grade newer than the remote is kept', () async {
    await db().putCourseGrade(grade(updatedAtMs: 3000));

    await applyGrade(remoteGrade(2000));

    final local = db().getCourseGradeById('c1')!;
    expect(local.gradeLetter, 'A-');
    expect(local.dirty, isTrue);
    expect(db().getConflicts(), isEmpty);
  });

  // the local time comes from the device clock, so a newer server time proves nothing
  test('a dirty local grade keeps its edit over a newer remote', () async {
    await db().putCourseGrade(grade(updatedAtMs: 1000));

    await applyGrade(remoteGrade(2000));

    final local = db().getCourseGradeById('c1')!;
    expect(local.gradeLetter, 'A-');
    expect(local.dirty, isTrue);
    final conflict = db().getConflicts().single;
    expect(conflict.collection, 'courseGrades');
    expect(conflict.entityId, 'c1');
    expect(conflict.resolvedWithRemote, isFalse);
  });

  test('a remote deleted grade marks the local one deleted', () async {
    await db().putCourseGrade(grade(dirty: false));

    await applyGrade(remoteGrade(2000, deleted: true));

    expect(db().getCourseGradeById('c1')!.deleted, isTrue);
    expect(db().courseGrades(), isEmpty);
  });

  test('a remote assignment without a name is skipped', () async {
    final data = remoteGrade(2000);
    data['assignments'] = [
      {'id': 'x1', 'weight': 1, 'maximumScore': 10},
      {'id': 'x2', 'name': 'lab', 'weight': 'heavy', 'maximumScore': 10},
      {'id': 'x3', 'name': 'essay', 'weight': 0.5, 'maximumScore': 20},
    ];

    await applyGrade(data);

    final kept = db().getCourseGradeById('c1')!.assignments;
    expect(kept.map((a) => a.id), ['x3']);
    expect(kept.single.earnedScore, isNull);
  });

  test(
    'applyRemoteCourse stores the code and courseToRemote sends it',
    () async {
      await applyRemoteCourse(
        db(),
        uid: 'u',
        id: 'c1',
        data: {
          'name': 'Programming',
          'code': 'CSCI 151',
          'updatedAt': at(2000),
        },
      );

      final course = db().getCourseById('c1')!;
      expect(course.code, 'CSCI 151');
      expect(courseToRemote(course)['code'], 'CSCI 151');

      await applyRemoteCourse(
        db(),
        uid: 'u',
        id: 'c1',
        data: {
          'name': 'Programming',
          'code': 'CSCI 152',
          'updatedAt': at(3000),
        },
      );
      expect(db().getCourseById('c1')!.code, 'CSCI 152');
    },
  );

  test('a newer remote semester replaces a clean local one', () async {
    await db().putSemester(semester(dirty: false));

    await applySemester(remoteSemester(2000));

    final local = db().getSemesterById('s1')!;
    expect(local.name, 'Spring 2027');
    expect(local.position, 3);
    expect(local.dirty, isFalse);
  });

  test('a dirty local semester newer than the remote is kept', () async {
    await db().putSemester(semester(updatedAtMs: 3000));

    await applySemester(remoteSemester(2000));

    expect(db().getSemesterById('s1')!.name, 'Fall 2026');
    expect(db().getConflicts(), isEmpty);
  });

  test('a dirty local semester keeps its edit over a newer remote', () async {
    await db().putSemester(semester(updatedAtMs: 1000));

    await applySemester(remoteSemester(2000));

    expect(db().getSemesterById('s1')!.name, 'Fall 2026');
    expect(db().getSemesterById('s1')!.dirty, isTrue);
    expect(db().getConflicts().single.collection, 'semesters');
  });

  test('a remote deleted semester marks the local one deleted', () async {
    await db().putSemester(semester(dirty: false));

    await applySemester(remoteSemester(2000, deleted: true));

    expect(db().getSemesterById('s1')!.deleted, isTrue);
    expect(db().semesters(), isEmpty);
  });

  test('a locally deleted semester is pushed as deleted', () async {
    final deleted = semester()..deleted = true;

    final firestore = await pushRecords(semesters: [deleted]);

    expect(
      firestore.sets['users/${db().currentUid}/semesters/s1']!['deleted'],
      isTrue,
    );
    expect(db().getSemesterById('s1')!.dirty, isFalse);
  });

  test('remote assignments that are not a list leave none', () async {
    final data = remoteGrade(2000)..['assignments'] = {'id': 'x1'};

    await applyGrade(data);

    expect(db().getCourseGradeById('c1')!.assignments, isEmpty);
  });

  Future<void> applyDeletedCourse() => applyRemoteCourse(
    db(),
    uid: 'u',
    id: 'c1',
    data: {'name': 'Programming', 'deleted': true, 'updatedAt': at(5000)},
  );

  test('a remotely deleted course retires its grade', () async {
    await db().putCourseGrade(grade(dirty: false));

    await applyDeletedCourse();

    final local = db().getCourseGradeById('c1')!;
    expect(local.deleted, isTrue);
    expect(local.dirty, isTrue);
    expect(courseGradeToRemote(local)['deleted'], isTrue);
  });

  test('a remotely deleted course retires a dirty grade', () async {
    await applyRemoteCourse(
      db(),
      uid: 'u',
      id: 'c1',
      data: {'name': 'Programming', 'updatedAt': at(2000)},
    );
    await db().putCourseGrade(grade(updatedAtMs: 3000));

    await applyDeletedCourse();

    expect(db().getCourseById('c1')!.deleted, isTrue);
    final local = db().getCourseGradeById('c1')!;
    expect(local.deleted, isTrue);
    expect(local.dirty, isTrue);
  });
}
