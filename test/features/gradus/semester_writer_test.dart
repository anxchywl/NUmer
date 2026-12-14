import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/grade_storage.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/study_sync.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/semester_writer.dart';
import 'package:numer_app/features/gradus/term.dart';

import 'gradus_fakes.dart';

const _fall = Term(2026, Season.fall);

List<String> _names() => [
  for (final s
      in GradeStorage.semesters()
        ..sort((a, b) => b.position.compareTo(a.position)))
    s.name,
];

void main() {
  useGradusStorage();

  test('a name is read in any language', () {
    expect(Term.parse(' fall 2026'), _fall);
    expect(Term.parse('Осень 2026'), _fall);
    expect(Term.parse('Күз 2026'), _fall);
    expect(Term.parse('Year 2026'), isNull);
    expect(Term.parse('First'), isNull);
    expect(_fall.next, const Term(2027, Season.spring));
    expect(const Term(2027, Season.spring).next, const Term(2027, Season.fall));
  });

  test('a semester goes to its place in time and is added once', () async {
    await SemesterWriter.add(_fall, 'Fall 2026');
    await SemesterWriter.add(const Term(2027, Season.spring), 'Spring 2027');
    await SemesterWriter.add(const Term(2025, Season.fall), 'Fall 2025');
    await SemesterWriter.add(const Term(2026, Season.spring), 'Spring 2026');
    await SemesterWriter.add(_fall, 'Осень 2026');
    expect(_names(), ['Spring 2027', 'Fall 2026', 'Spring 2026', 'Fall 2025']);
  });

  test('a kept course never sends an empty grade over a real one', () async {
    await Storage.saveCourses([
      const Course(
        id: 'a',
        name: 'a',
        day: '',
        start: '',
        end: '',
        colorValue: 0,
      ),
    ]);
    final id = await SemesterWriter.add(_fall, 'Fall 2026');
    await SemesterWriter.pin(['a', 'unknown'], id);
    final record = GradeStorage.courseGrades().single;
    expect((record.id, record.semesterId), ('a', id));
    final sent = courseGradeToRemote(
      LocalDatabase.instance.getCourseGradeById('a')!,
    );
    expect(sent.containsKey('gradeLetter'), isFalse);
    expect(sent.containsKey('assignments'), isFalse);
  });
}
