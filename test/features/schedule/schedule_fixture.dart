import 'package:flutter/foundation.dart';
import 'package:numer_app/features/schedule/data/class_plan.dart';
import 'package:numer_app/features/schedule/data/class_plans.dart';
import 'package:numer_app/features/schedule/data/class_timetable.dart';
import 'package:numer_app/features/schedule/data/class_timetable_source.dart';
import 'package:numer_app/features/schedule/data/course_rules.dart';

final termStart = DateTime.utc(2027, 1, 11);
final termEnd = DateTime.utc(2027, 4, 23);

ClassMeet meet(int day, int from, int to, {String room = '7E.329'}) =>
    ClassMeet(
      weekday: day,
      from: from,
      to: to,
      room: room,
      first: termStart,
      last: termEnd,
    );

ClassSection section(
  String id,
  List<ClassMeet> meets, {
  int taken = 0,
  int seats = 10,
}) => ClassSection(
  id: id,
  meets: meets,
  teachers: 'Teacher $id',
  taken: taken,
  seats: seats,
);

ClassCourse course(String code, Map<String, List<ClassSection>> parts) =>
    ClassCourse(
      code: code,
      title: 'Title of $code',
      parts: [
        for (final MapEntry(:key, :value) in parts.entries)
          ClassPart(kind: key, sections: value),
      ],
    );

// physics has a morning and an evening lab, algebra sits where the morning one is
final physics = course('PHYS 161', {
  'L': [
    section('1L', [meet(1, 540, 590), meet(3, 540, 590)]),
  ],
  'Lb': [
    section('1Lb', [meet(2, 600, 710)], taken: 6),
    section('2Lb', [meet(2, 600, 710)], taken: 10),
    section('3Lb', [meet(4, 900, 1010)]),
  ],
});
final algebra = course('MATH 161', {
  'L': [
    section('1L', [meet(2, 600, 650), meet(4, 600, 650)]),
    section('2L', [meet(1, 660, 710), meet(3, 660, 710)]),
  ],
});
final history = course('HST 100', {
  'L': [section('1L', const [], taken: 10)],
});

ClassTerm term([List<ClassCourse>? courses]) => ClassTerm(
  id: '826',
  from: termStart,
  to: termEnd,
  courses: courses ?? [algebra, history, physics],
);

ClassTimetable timetable([List<ClassTerm>? terms]) => ClassTimetable(
  checkedAt: DateTime.utc(2027),
  terms: terms ?? [term()],
  periods: [
    (from: DateTime.utc(2027, 3), to: DateTime.utc(2027, 3, 8), isExams: false),
    (
      from: DateTime.utc(2027, 4, 26),
      to: DateTime.utc(2027, 5, 6),
      isExams: true,
    ),
  ],
);

const rulebook = CourseRulebook({
  '826': {
    'PHYS 161': [
      'MATH 161 Calculus I (C and above)',
      '',
      '',
      'SoE',
      '',
      '',
      '',
    ],
  },
});

const physicsPick = ClassPick(
  code: 'PHYS 161',
  color: 0,
  sections: {'L': '1L', 'Lb': '1Lb'},
);
const algebraPick = ClassPick(
  code: 'MATH 161',
  color: 1,
  sections: {'L': '2L'},
);

class FakeTimetable implements ClassTimetableSource {
  FakeTimetable(this.shown, {this.newer});

  final ClassTimetable shown;
  ClassTimetable? newer;
  var reads = 0;

  @override
  Future<ClassTimetable> saved() async {
    reads++;
    return shown;
  }

  @override
  Future<ClassTimetable?> latest() async => newer;

  @override
  Future<CourseRulebook> rules() async => rulebook;
}

class FakePlans extends ChangeNotifier implements ClassPlanStore {
  FakePlans([List<ClassPick> picks = const []]) {
    if (picks.isNotEmpty) saved['826'] = picks;
  }

  final saved = <String, List<ClassPick>>{};
  final selected = <String, String>{};
  final names = <String, String>{};
  int _nextSlot = 2;

  @override
  String nameOf(String id) => names[id] ?? '';

  @override
  Future<void> rename(String id, String name) async {
    names[id] = name;
    notifyListeners();
  }

  @override
  List<String> idsOf(String termId) =>
      saved.keys.where((id) => termOfPlan(id) == termId).toList();

  @override
  String? selectedOf(String termId) => selected[termId];

  @override
  Future<void> select(String termId, String id) async {
    selected[termId] = id;
    notifyListeners();
  }

  @override
  Future<String?> add(
    String termId,
    List<ClassPick> picks, {
    String name = '',
  }) async {
    final id = idsOf(termId).isEmpty ? termId : '$termId~${_nextSlot++}';
    names[id] = name;
    await save(id, picks);
    return id;
  }

  @override
  Future<void> remove(String termId, String id) async {
    saved.remove(id);
    notifyListeners();
  }

  @override
  List<ClassPick> picksOf(String termId) => saved[termId] ?? const [];

  @override
  Future<void> save(String termId, List<ClassPick> picks) async {
    saved[termId] = picks;
    notifyListeners();
  }
}
