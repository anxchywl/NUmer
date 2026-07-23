import 'package:numer_app/app/app_state.dart';

import 'course.dart';
import 'course_format.dart';

// zero for a course without credits and without a goal of its own
double weeklyGoalHours(AppState state, Course course) {
  final custom = state.goalHoursForCourse(course.id) ?? 0;
  return custom > 0 ? custom : defaultGoalHours(course);
}

double defaultGoalHours(Course course) {
  final credits = course.credits ?? 0;
  if (credits <= 0) return 0;
  return credits * hoursPerCreditForLevel(course.expLevel ?? 3);
}
