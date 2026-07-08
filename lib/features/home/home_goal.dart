import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/courses/courses.dart';

int dailyGoalSeconds(AppState state) {
  if (state.progressView == ProgressView.off) return 0;
  return state.courses.fold(
    0,
    (total, course) =>
        total + (weeklyGoalHours(state, course) * 3600 / 7).round(),
  );
}
