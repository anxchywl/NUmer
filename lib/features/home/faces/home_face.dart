import 'package:flutter/widgets.dart';

import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/features/news/news.dart';

import '../grid/home_widget.dart';
import 'habits/habits_face.dart';
import 'today/today_face.dart';
import 'upcoming/upcoming_face.dart';
import 'week/week_face.dart';

// what a tile can open, home itself knows nothing about tabs or modules
class HomeActions {
  const HomeActions({
    required this.openStudy,
    required this.openHabits,
    required this.openGroups,
    required this.openGpa,
    required this.openableModules,
    required this.openUpcoming,
    required this.openInModule,
  });

  final VoidCallback openStudy;
  final VoidCallback openHabits;
  final VoidCallback openGroups;

  // null while the gpa module is not visible
  final VoidCallback? openGpa;
  final Set<String> openableModules;
  final bool Function(BuildContext, UpcomingItem) openUpcoming;
  final bool Function(BuildContext, FeedItem) openInModule;
}

// draws at homeTileSize(size), the grid scales it, clips it and gives it its fill
class HomeFace extends StatelessWidget {
  const HomeFace({
    super.key,
    required this.kind,
    required this.size,
    required this.actions,
  });

  final HomeWidgetKind kind;
  final HomeWidgetSize size;
  final HomeActions actions;

  @override
  Widget build(BuildContext context) => switch (kind) {
    HomeWidgetKind.today => TodayFace(size: size, actions: actions),
    HomeWidgetKind.habits => HabitsFace(size: size, actions: actions),
    HomeWidgetKind.upcoming => UpcomingFace(size: size, actions: actions),
    HomeWidgetKind.week => WeekFace(size: size, actions: actions),
    _ => const SizedBox.expand(),
  };
}

// the same tile with example content, for the add widget sheet
class HomeFacePreview extends StatelessWidget {
  const HomeFacePreview({super.key, required this.kind, required this.size});

  final HomeWidgetKind kind;
  final HomeWidgetSize size;

  @override
  Widget build(BuildContext context) => switch (kind) {
    HomeWidgetKind.today => TodayFaceExample(size: size),
    HomeWidgetKind.habits => HabitsFaceExample(size: size),
    HomeWidgetKind.upcoming => UpcomingFaceExample(size: size),
    HomeWidgetKind.week => WeekFaceExample(size: size),
    _ => const SizedBox.expand(),
  };
}
