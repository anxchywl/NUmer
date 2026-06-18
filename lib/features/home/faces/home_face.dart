import 'package:flutter/widgets.dart';

import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/features/news/news.dart';

import '../grid/home_widget.dart';
import 'gpa/gpa_face.dart';
import 'group/group_face.dart';
import 'news/news_face.dart';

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
    HomeWidgetKind.group => GroupFace(size: size, onOpen: actions.openGroups),
    HomeWidgetKind.gpa => GpaFace(size: size, onOpen: actions.openGpa),
    HomeWidgetKind.news => NewsFace(
      size: size,
      openInModule: actions.openInModule,
    ),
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
    HomeWidgetKind.group => GroupFaceExample(size: size),
    HomeWidgetKind.gpa => GpaFaceExample(size: size),
    HomeWidgetKind.news => NewsFaceExample(size: size),
    _ => const SizedBox.expand(),
  };
}
