import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/schedule/data/course_needs.dart';

List<List<String>>? _codes(String text) => needsOf(
  text,
)?.map((group) => [for (final need in group) need.code]).toList();

void main() {
  test('a course is taken apart into code, title and grade', () {
    final need = needsOf('MATH 161 Calculus I (C and above)')!.single.single;
    expect(
      (need.code, need.title, need.grade, need.isAtLeast),
      ('MATH 161', 'Calculus I', 'C', true),
    );
    final passed = needsOf('MINE 690 Thesis I (P)')!.single.single;
    expect((passed.grade, passed.isAtLeast), ('P', false));
  });

  test('any of a group, and every group', () {
    expect(_codes('A 1 One (C and above) OR B 2 Two (P)'), [
      ['A 1', 'B 2'],
    ]);
    expect(_codes('A 1 One (P) AND (B 2 Two (P) OR C 3 Three (P))'), [
      ['A 1'],
      ['B 2', 'C 3'],
    ]);
    expect(_codes('(A 1 One (P) AND B 2 Two (P))'), [
      ['A 1'],
      ['B 2'],
    ]);
  });

  test('words that may mean either are left to the registrar', () {
    expect(needsOf('A 1 One (P) AND B 2 Two (P) OR C 3 Three (P)'), isNull);
    expect(needsOf('(A 1 One (P) AND B 2 Two (P)) OR C 3 Three (P)'), isNull);
  });

  test('tests and ranges of courses keep their words', () {
    expect(_codes('Subject "HST" BETWEEN 100 and 499'), [
      ['HST 100–499'],
    ]);
    expect(_codes('KLL "[C1.1] Advanced"'), [
      ['KLL [C1.1] Advanced'],
    ]);
  });
}
