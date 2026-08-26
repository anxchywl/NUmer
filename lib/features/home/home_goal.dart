import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';

// a completed course asks for no more time
int dailyGoalSeconds(AppState state, {Set<String> completed = const {}}) {
  if (state.progressView == ProgressView.off) return 0;
  return state.courses.fold(
    0,
    (total, course) => completed.contains(course.id)
        ? total
        : total + (weeklyGoalHours(state, course) * 3600 / 7).round(),
  );
}
