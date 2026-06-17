import 'package:flutter/foundation.dart';
import 'package:numer_app/features/gradus/gradus.dart';

@immutable
class GpaFaceCourse {
  const GpaFaceCourse({
    required this.name,
    required this.letter,
    required this.credits,
    this.code = '',
    this.isBest = false,
  });

  final String name;
  final String letter;
  final double credits;
  final String code;

  // one course at most, the tile marks it with the accent
  final bool isBest;

  // the longest honest name that fits, whole words only
  String nameIn(int characters) {
    if (name.length <= characters) return name;
    if (code.isNotEmpty && code.length <= characters) return code;
    final words = name.split(RegExp(r'\s+'));
    var short = words.first;
    for (final word in words.skip(1)) {
      if (short.length + word.length + 1 > characters) break;
      short = '$short $word';
    }
    return short;
  }
}

@immutable
class GpaFaceData {
  const GpaFaceData({
    this.semester = '',
    this.gpa,
    this.cgpa,
    this.target,
    this.credits = 0,
    this.courses = const [],
  });

  factory GpaFaceData.of(GradesOverview overview) {
    final current = overview.current;
    if (current == null) return GpaFaceData(target: overview.target);
    final graded = [
      for (final course in current.courses)
        if (course.letter != null) course,
    ];
    CourseResult? best;
    for (final course in graded) {
      final points = course.points;
      if (points != null && points > (best?.points ?? -1)) best = course;
    }
    return GpaFaceData(
      semester: current.name,
      gpa: current.gpa,
      cgpa: overview.cgpa,
      target: overview.target,
      credits: current.credits,
      courses: [
        for (final course in graded)
          GpaFaceCourse(
            name: course.name,
            code: course.code,
            letter: course.letter!,
            credits: course.credits,
            isBest: graded.length > 1 && identical(course, best),
          ),
      ],
    );
  }

  final String semester;
  final double? gpa;
  final double? cgpa;
  final double? target;
  final double credits;
  final List<GpaFaceCourse> courses;

  // in hundredths, positive above the target, null without one
  int? get overTarget {
    final (gpa, target) = (this.gpa, this.target);
    if (gpa == null || target == null) return null;
    return gpaHundredths(gpa) - gpaHundredths(target);
  }
}
