import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradus_feature/gradus_feature.dart' as gradus;
import 'package:numer_app/features/gradus/gradus.dart';

// keeps a transcript in memory and answers the way the store does
class FakeGrades extends ChangeNotifier implements GradesStore {
  FakeGrades(this.transcript, {this.goal});

  gradus.Transcript transcript;
  double? goal;

  @override
  GradesOverview overview(String uid) => GradesOverview.of(
    transcript,
    target: goal,
    colors: const {'Calculus II': 0xFF3B82F6, 'General Physics I': 0xFFF59E0B},
  );

  @override
  double? target(String uid) => goal;

  @override
  Future<void> setTarget(String uid, double? target) async {
    goal = target;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

gradus.Course gradedCourse(
  String name, {
  String semester = 'fall',
  double credits = 6,
  String? letter,
  List<(String, double, double?)> work = const [],
  double outOf = 100,
}) => gradus.Course(
  id: name,
  semesterId: semester,
  title: name,
  credits: credits,
  grade: letter == null ? null : gradusScale.byLetter(letter),
  assignments: [
    for (final (title, weight, score) in work)
      gradus.Assignment(
        id: title,
        courseId: name,
        name: title,
        weight: weight,
        maximumScore: outOf,
        earnedScore: score,
      ),
  ],
);
