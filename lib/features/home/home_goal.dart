import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';

// a completed course and one of another semester ask for no more time
int dailyGoalSeconds(AppState state, {Set<String> without = const {}}) {
  if (state.progressView == ProgressView.off) return 0;
  return state.courses.fold(
    0,
    (total, course) => without.contains(course.id)
        ? total
        : total + (weeklyGoalHours(state, course) * 3600 / 7).round(),
  );
}
