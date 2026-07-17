import 'package:flutter_test/flutter_test.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:numer_app/features/gradus/grade_format.dart';
import 'package:numer_app/features/gradus/grade_need.dart';
import 'package:numer_app/features/gradus/grade_need_text.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations_en.dart';
import 'package:numer_app/l10n/app_localizations_ru.dart';

import 'grades_screen_fakes.dart';

final _semester = gradus.Semester(id: 'fall', name: 'Fall', position: 1);

CourseResult _result(List<(String, double, double?)> work, {String? letter}) =>
    GradesOverview.of(
      gradus.Transcript(
        semesters: [_semester],
        courses: [gradedCourse('c', work: work, letter: letter)],
      ),
    ).courseResult('c')!;

String? _text(List<(String, double, double?)> work, {String? letter}) {
  final need = gradeNeed(_result(work, letter: letter));
  return need == null ? null : gradeNeedText(AppLocalizationsEn(), need);
}

void main() {
  test('the final keeps the letter of the board', () {
    expect(_text(calculusWork), '82% on the final keeps A-');
  });

  test('one percent less would lose the letter', () {
    for (final marks in [
      [96.0, 98.0, 92.0, 90.0],
      [71.0, 64.0, 88.0, 59.0],
      [100.0, 85.5, 90.25, 77.0],
    ]) {
      final work = [
        ('Quizzes', 20.0, marks[0]),
        ('Homework', 10.0, marks[1]),
        ('Midterm 1', 20.0, marks[2]),
        ('Midterm 2', 20.0, marks[3]),
      ];
      final before = _result([...work, ('Final', 30, null)]);
      final need = gradeNeed(before)!.percent.toDouble();
      expect(_result([...work, ('Final', 30, need)]).letter, before.letter);
      expect(
        _result([...work, ('Final', 30, need - 1)]).letter,
        isNot(before.letter),
      );
    }
  });

  test('several open pieces or free weight are what is left', () {
    expect(
      _text([('A', 40, 90), ('B', 30, null), ('C', 30, null)]),
      '90% in what is left keeps A-',
    );
    // half of the grade is not assigned to anything yet
    expect(
      _text([('A', 40, 90), ('Final', 10, null)]),
      '90% in what is left keeps A-',
    );
    expect(_text([('A', 40, 90)]), '90% in what is left keeps A-');
  });

  test('a failing course hears what a pass takes, or that none is left', () {
    expect(
      _text([('A', 50, 40), ('Final', 50, null)]),
      '60% on the final gets a D',
    );
    expect(
      _text([('A', 80, 30), ('Final', 20, null)]),
      'A pass is out of reach',
    );
    // exactly every point of the rest
    expect(
      _text([('A', 50, 0), ('Final', 50, null)]),
      '100% on the final gets a D',
    );
  });

  test('nothing left and nothing to lose', () {
    expect(_text([('A', 60, 90), ('B', 40, 70)]), 'Everything is graded');
    expect(_text([('A', 95, 100), ('B', 5, null)]), 'A is safe');
  });

  test('no line without marks or beside a chosen letter', () {
    expect(_text([('Final', 100, null)]), isNull);
    expect(_text([], letter: 'B'), isNull);
    expect(_text([('A', 40, 90)], letter: 'W'), isNull);
  });

  test('a name keeps its capitals when they carry meaning', () {
    expect(
      _text([('A', 70, 90), ('SQL quiz', 30, null)]),
      '90% on the SQL quiz keeps A-',
    );
    final need = gradeNeed(_result(calculusWork))!;
    expect(
      gradeNeedText(AppLocalizationsRu(), need),
      '82% за «Final» сохранят A-',
    );
  });

  test('a blank name or one with spaces around it is no trouble', () {
    GradeNeed on(String name) =>
        GradeNeed(GradeNeedKind.keep, letter: 'A-', percent: 82, on: name);
    for (final name in ['', ' ', '   ']) {
      expect(
        gradeNeedText(AppLocalizationsEn(), on(name)),
        '82% in what is left keeps A-',
      );
      expect(
        gradeNeedText(AppLocalizationsRu(), on(name)),
        '82% за остальное сохранят A-',
      );
    }
    expect(
      gradeNeedText(AppLocalizationsEn(), on('  Final exam ')),
      '82% on the final exam keeps A-',
    );
    expect(
      gradeNeedText(AppLocalizationsEn(), on('Q')),
      '82% on the Q keeps A-',
    );
  });

  test('a percent is never rounded up to the next letter', () {
    expect(formatPercent('en', 94.96), '94.9');
    expect(formatPercent('ru', 93.4), '93,4');
    expect(formatPercent('en', 90), '90');
  });

  test('a new semester is named for its date', () {
    String on(int month) =>
        semesterNameOn(AppLocalizationsEn(), DateTime(2026, month, 1));
    expect(
      [for (var m = 1; m <= 12; m++) on(m)],
      [
        for (var m = 1; m <= 5; m++) 'Spring 2026',
        for (var m = 6; m <= 7; m++) 'Summer 2026',
        for (var m = 8; m <= 12; m++) 'Fall 2026',
      ],
    );
  });
}
