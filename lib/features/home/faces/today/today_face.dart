import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/day_watch.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/features/study/study.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../../grid/home_widget.dart';
import '../../home_goal.dart';
import '../home_face.dart';
import 'today_face_data.dart';
import 'today_face_view.dart';

class TodayFace extends StatefulWidget {
  const TodayFace({
    super.key,
    required this.size,
    required this.actions,
    this.now = DateTime.now,
  });

  final HomeWidgetSize size;
  final HomeActions actions;
  final DateTime Function() now;

  @override
  State<TodayFace> createState() => _TodayFaceState();
}

class _TodayFaceState extends State<TodayFace> with DayWatch {
  TodayFaceData? _last;

  @override
  DateTime Function() get clock => widget.now;

  @override
  void onNewDay() => context.read<AppState>().refreshDay();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    // signing out empties the state while home is still fading away
    final completed = watchCompletedCourses(context);
    final earlier = StudyGrades.watch(context, state.courses).earlier;
    if (state.isHydrated || _last == null) {
      _last = todayFaceDataOf(state, completed: completed, earlier: earlier);
    }
    return TodayFaceView(
      data: _last!,
      size: widget.size,
      onOpen: widget.actions.openStudy,
    );
  }
}

TodayFaceData todayFaceDataOf(
  AppState state, {
  Set<String> completed = const {},
  Set<String> earlier = const {},
}) {
  // the statistics screen leaves out deleted courses and other semesters too
  final studied = [
    for (final course in state.courses)
      if (state.todaySecondsFor(course.id) case final seconds
          when seconds > 0 && !earlier.contains(course.id))
        TodayCourse(
          id: course.id,
          name: courseNameWithoutParentheses(course.name),
          color: course.color,
          seconds: seconds,
        ),
  ]..sort((a, b) => b.seconds.compareTo(a.seconds));
  return TodayFaceData(
    studied: studied,
    goalSeconds: dailyGoalSeconds(state, without: completed.union(earlier)),
    hasCourses: state.courses.isNotEmpty,
    session: _sessionOf(state),
  );
}

TodaySession? _sessionOf(AppState state) {
  final active = activeSessionInfo(state);
  if (active == null) return null;
  final course = state.courses.where((c) => c.id == active.id).firstOrNull;
  if (course == null) return null;
  return TodaySession(
    courseName: courseNameWithoutParentheses(course.name),
    shown: () => switch (active.kind) {
      'timer' => state.currentElapsedTimer(active.id),
      'stopwatch' => state.currentElapsedStopwatch(active.id),
      _ => state.currentPomodoroRemaining(active.id),
    },
  );
}

class TodayFaceExample extends StatelessWidget {
  const TodayFaceExample({super.key, required this.size});

  final HomeWidgetSize size;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: TodayFaceView(
      data: todayExample(AppLocalizations.of(context)!),
      size: size,
    ),
  );
}

TodayFaceData todayExample(AppLocalizations l10n) => TodayFaceData(
  studied: [
    TodayCourse(
      id: 'a',
      name: l10n.homeExampleCourseA,
      color: courseColorChoices[4],
      seconds: 50 * 60,
    ),
    TodayCourse(
      id: 'b',
      name: l10n.homeExampleCourseB,
      color: courseColorChoices[1],
      seconds: 30 * 60,
    ),
  ],
  goalSeconds: 2 * 60 * 60,
  hasCourses: true,
);
