import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/home/home_fakes.dart' show course;
import 'shell_fakes.dart';

class _PomodoroState extends FakeShellState {
  _PomodoroState({this.courses = const []});

  @override
  final List<Course> courses;

  @override
  int todaySecondsFor(String id) => 0;

  @override
  String? get activeSessionKind => 'pomodoro';

  @override
  String? get activeSessionCourseId => 'math';
}

void _push(BuildContext context, Course course) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => Scaffold(body: Text('page of ${course.name}')),
  ),
);

Future<void> _pump(WidgetTester tester, _PomodoroState state) async {
  SharedPreferences.setMockInitialValues({});
  final config = AppConfigService(
    prefs: await SharedPreferences.getInstance(),
    fetch: () async => {},
    build: 10,
  );
  await pumpShell(tester, config, state: state, openCourse: _push);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a running pomodoro opens its course', (tester) async {
    await _pump(
      tester,
      _PomodoroState(courses: [course('math', 'Calculus II')]),
    );
    expect(find.text('page of Calculus II'), findsOneWidget);
  });

  testWidgets('a pomodoro of a deleted course opens nothing', (tester) async {
    await _pump(tester, _PomodoroState());
    expect(find.textContaining('page of'), findsNothing);
  });
}
