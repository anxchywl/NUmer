import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/data/majors.dart';
import 'package:numer_app/features/account/widgets/major_field.dart';

void main() {
  test('short names, words and russian lead to the major', () {
    expect(majorsLike('cs').first, 'Computer Science');
    expect(majorsLike('comp').first, 'Computer Science');
    expect(majorsLike('aero').first, 'Mechanical and Aerospace Engineering');
    expect(majorsLike('эконом'), ['Economics']);
    expect(majorsLike('  ELECTRICAL  comp').first, startsWith('Electrical'));
    expect(majorsLike('zzz'), isEmpty);
    expect(majorsLike('').length, greaterThan(60));
  });

  test('only a real major is kept', () {
    final field = MajorController();
    addTearDown(field.dispose);

    field.text = 'wizardry';
    expect(field.chosen, isEmpty);
    field.settle();
    expect(field.text, isEmpty);

    field.text = 'computer science';
    field.settle();
    expect(field.text, 'Computer Science');

    field.text = 'Computer Sci';
    expect(field.chosen, 'Computer Science');
    field.settle();
    expect(field.text, 'Computer Science');

    field.text = '';
    field.settle();
    expect(field.chosen, isEmpty);
  });

  test('a major written freely before stays until another is chosen', () {
    final field = MajorController(major: 'CS and Math');
    addTearDown(field.dispose);

    expect(field.chosen, 'CS and Math');
    field.text = 'CS and';
    field.settle();
    expect(field.text, 'CS and Math');
    field.choose('Mathematics');
    field.text = 'x';
    field.settle();
    expect(field.text, 'Mathematics');
  });
}
