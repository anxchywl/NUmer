import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';

// a course that was never switched opens where it has something
CourseHalf courseHalfOf(
  BuildContext context,
  Course course,
  CourseResult? result,
) {
  final uid = watchGradesUid(context);
  final last = context.read<GradesStore>().half(uid, course.id);
  final hasCredits = (course.credits ?? 0) > 0;
  if (last != null && (last == CourseHalf.time || hasCredits)) return last;
  if (context.read<AppState>().minutesFor(course.id) > 0) {
    return CourseHalf.time;
  }
  if (result != null && (result.isChosen || result.work.isNotEmpty)) {
    return CourseHalf.grades;
  }
  return CourseHalf.time;
}
