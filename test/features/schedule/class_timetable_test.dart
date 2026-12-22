import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/schedule/data/class_plan.dart';
import 'package:numer_app/features/schedule/data/class_timetable.dart';
import 'package:numer_app/features/schedule/data/course_rules.dart';

import 'schedule_fixture.dart';

void main() {
  test('reads the timetable and the requirements that ship', () {
    final shown = ClassTimetable.parse(
      File('assets/schedule/classes.json').readAsStringSync(),
    );
    final spring = shown.termOf('826')!;
    final algorithms = spring.courseOf('CSCI 270')!;
    expect(algorithms.title, 'Algorithms');
    expect(algorithms.parts.single.sections.first.meets, hasLength(3));
    expect(algorithms.parts.single.sections.first.meets.first.room, onlineRoom);
    final rules = CourseRulebook.parse(
      File('assets/schedule/requirements.json').readAsStringSync(),
    );
    expect(
      rules.of(spring.id, 'CSCI 245')!.before,
      'CSCI 152 Performance and Data Structures (C- and above)',
    );
    expect(rules.of(spring.id, 'CSCI 245')!.priorities, [
      'Computer Science',
      '',
      '',
      '',
    ]);
    // a course of two schools
    final shared = spring.courses.firstWhere((one) => one.code.contains('/'));
    expect(rules.of(spring.id, shared.code), isNotNull);
    expect(rules.of('1', 'CSCI 245'), isNull);
  });

  test('refuses a version it does not know', () {
    expect(() => ClassTimetable.parse('{"version":2}'), throwsFormatException);
    expect(() => CourseRulebook.parse('{"version":2}'), throwsFormatException);
  });

  test('finds a course by its code however it is written, and by its name', () {
    List<String> found(String text) => [
      for (final course in term().search(text)) course.code,
    ];
    expect(found('phys161'), ['PHYS 161']);
    expect(found('161'), ['MATH 161', 'PHYS 161']);
    expect(found('Title hst'), ['HST 100']);
    expect(found('  '), isEmpty);
    expect(found('art'), isEmpty);
    expect(found('teacher 3lb'), ['PHYS 161']);
  });

  test('knows breaks and exams', () {
    final shown = timetable();
    final spring = shown.termOf('826')!;
    expect(shown.kindOf(spring, termStart), ClassDayKind.classes);
    expect(shown.kindOf(spring, DateTime.utc(2027, 3, 3)), ClassDayKind.off);
    expect(shown.kindOf(spring, DateTime.utc(2027, 4, 27)), ClassDayKind.exams);
    expect(shown.defaultTerm(termEnd), spring);
    expect(shown.defaultTerm(DateTime.utc(2027, 6)), isNull);
  });

  test('picks survive being stored', () {
    final picks = decodePicks(encodePicks(const [physicsPick, algebraPick]));
    expect(picks, const [physicsPick, algebraPick]);
    expect(encodePicks(const []), isNull);
    expect(decodePicks(null), isEmpty);
  });

  test('names a course whose lab the timetable dropped', () {
    final lecture = course('PHYS 161', {
      'L': [
        section('1L', [meet(1, 540, 590)]),
      ],
    });
    const picks = [
      ClassPick(code: 'PHYS 161', color: 0, sections: {'L': '1L', 'Lb': '1Lb'}),
    ];
    final plan = ClassPlan(term([lecture]), picks);
    expect(plan.lost, ['PHYS 161']);
    expect(plan.classes, hasLength(1));
    expect(ClassPlan(term(), picks).lost, isEmpty);
  });

  test('lays the picks over the days and names what is gone', () {
    final plan = ClassPlan(term(), const [
      physicsPick,
      ClassPick(code: 'MATH 161', color: 1, sections: {'L': '9L'}),
      ClassPick(code: 'GONE 1', color: 2, sections: {'L': '1L'}),
    ]);
    expect(plan.lost, ['MATH 161', 'GONE 1']);
    expect(plan.on(termStart).single.planned.section.id, '1L');
    expect(plan.hasClassesOn(DateTime.utc(2027, 1, 15)), isFalse);
    expect(plan.on(DateTime.utc(2027, 1, 4)), isEmpty);
  });
}
