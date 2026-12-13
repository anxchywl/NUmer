import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:intl/date_symbol_data_local.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';

gradus.Course _course(
  String id, {
  String semester = 's1',
  double credits = 6,
  String? letter,
  double? earned,
}) => gradus.Course(
  id: id,
  semesterId: semester,
  title: id,
  credits: credits,
  grade: letter == null ? null : gradusScale.byLetter(letter),
  assignments: [
    if (earned != null)
      gradus.Assignment(
        id: 'a',
        courseId: id,
        name: 'Midterm',
        weight: 40,
        maximumScore: 100,
        earnedScore: earned,
      ),
  ],
);

final _fall = gradus.Semester(id: 's1', name: 'Fall 2026', position: 2);
final _spring = gradus.Semester(id: 's0', name: 'Spring 2026', position: 1);

void main() {
  setUpAll(initializeDateFormatting);

  final transcript = gradus.Transcript(
    semesters: [_spring, _fall],
    courses: [
      _course('Calculus', letter: 'A-'),
      _course('Physics', letter: 'B+'),
      _course('Coding', letter: 'A'),
      _course('History', letter: 'B', credits: 4),
      _course('Sport', letter: 'P', credits: 2),
      _course('Dropped', letter: 'W'),
      _course('Unmarked'),
      _course('Algebra', semester: 's0', letter: 'C'),
    ],
  );

  test('a semester is named in the language of the app', () {
    SemesterResult named(String name) => SemesterResult(
      id: 's',
      name: name,
      gpa: null,
      credits: 0,
      courses: const [],
    );
    final ru = lookupAppLocalizations(const Locale('ru'));
    expect(semesterTitle(ru, named('Fall 2026')), 'Осень 2026');
    expect(semesterTitle(ru, named('Күз 2026')), 'Осень 2026');
    expect(semesterTitle(ru, named('Exchange 2026')), 'Exchange 2026');
    expect(semesterTitle(ru, named('')), 'Семестр');
  });

  test('credits weigh the semester gpa and every semester the cumulative', () {
    final overview = GradesOverview.of(transcript);
    // (3.67 * 6 + 3.33 * 6 + 4 * 6 + 3 * 4) / 22
    expect(overview.current!.gpa, closeTo(78 / 22, 1e-9));
    expect(overview.cgpa, closeTo(90 / 28, 1e-9));
    expect(formatGpa('en', overview.current!.gpa!), '3.55');
    // the pass is attempted credit, the withdrawal and the empty course are not
    expect(overview.current!.credits, 24);
  });

  test('marked work gives the letter unless one is chosen', () {
    final overview = GradesOverview.of(
      gradus.Transcript(
        semesters: [_fall],
        courses: [
          _course('Calculus', earned: 91),
          _course('Physics', letter: 'C', earned: 91),
        ],
      ),
    );
    final [marked, chosen] = overview.current!.courses;
    expect((marked.letter, marked.points), ('A-', 3.67));
    expect((chosen.letter, chosen.points), ('C', 2.0));
    expect(chosen.percentage, closeTo(91, 1e-9));
    expect(overview.cgpa, closeTo((3.67 + 2) / 2, 1e-9));
  });

  test('a pass has a letter and no points', () {
    final courses = GradesOverview.of(transcript).current!.courses;
    final pass = courses.firstWhere((c) => c.id == 'Sport');
    expect((pass.letter, pass.points), ('P', null));
  });

  test('the newest semester with courses is current', () {
    expect(GradesOverview.of(transcript).current!.id, 's1');
    final early = gradus.Semester(id: 's2', name: 'Spring 2027', position: 3);
    expect(
      GradesOverview.of(
        transcript.copyWith(semesters: [_spring, _fall, early]),
      ).current!.id,
      's1',
    );
  });

  group('the current semester', () {
    tearDown(() => GradesOverview.clock = DateTime.now);

    final spring27 = gradus.Semester(id: 's2', name: 'Весна 2027', position: 3);
    String? currentOn(
      DateTime day,
      List<gradus.Semester> semesters,
      List<gradus.Course> courses,
    ) {
      GradesOverview.clock = () => day;
      return GradesOverview.of(
        gradus.Transcript(semesters: semesters, courses: courses),
      ).current?.id;
    }

    test('has begun, a prepared one waits for its time', () {
      final courses = [_course('Now'), _course('Next', semester: 's2')];
      final all = [_spring, _fall, spring27];
      expect(currentOn(DateTime(2026, 12, 27), all, courses), 's1');
      expect(currentOn(DateTime(2027, 1, 10), all, courses), 's2');
    });

    test('is the newest one while none has begun', () {
      final courses = [_course('Now'), _course('Next', semester: 's2')];
      expect(currentOn(DateTime(2026, 3), [_fall, spring27], courses), 's2');
    });

    test('is not told by a name without a time', () {
      final exchange = gradus.Semester(id: 'x', name: 'Exchange', position: 4);
      expect(
        currentOn(
          DateTime(2026, 12),
          [_fall, exchange],
          [_course('Now'), _course('Away', semester: 'x')],
        ),
        'x',
      );
    });
  });

  test('no grades means no gpa rather than zero', () {
    final overview = GradesOverview.of(
      gradus.Transcript(semesters: [_fall], courses: [_course('Calculus')]),
    );
    expect(overview.current!.gpa, isNull);
    expect(overview.cgpa, isNull);
    expect(GradesOverview.of(gradus.Transcript.empty).current, isNull);
  });

  test('the letter of a gpa is the highest one it reaches as printed', () {
    expect(gpaLetter(4), 'A');
    expect(gpaLetter(3.669), 'A-');
    expect(gpaLetter(3.42), 'B+');
    expect(gpaLetter(0.4), 'F');
  });

  test('hundredths are the ones that are printed', () {
    for (final gpa in [3.715, 3.055, 3.424, 2.675, 4.0, 1.005]) {
      expect(
        gpaHundredths(gpa) / 100,
        double.parse(formatGpa('en', gpa)),
        reason: '$gpa',
      );
    }
    expect(gpaHundredths((4 * 3 + 4 * 8 + 2.67 * 3) / 14), 371);
  });
}
