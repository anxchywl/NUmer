import 'dart:math' as math;

// what gradus accepts, a course above it cannot be graded
const maxCourseCredits = 24.0;

// the next whole number of credits, null where the way ends
double? stepCredits(double credits, int by, {required bool hasGrades}) {
  if (by > 0) {
    final next = credits.floorToDouble() + 1;
    return next > maxCourseCredits ? null : next;
  }
  final next = math.min(credits.ceilToDouble() - 1, maxCourseCredits);
  return next < (hasGrades ? 1 : 0) ? null : next;
}
