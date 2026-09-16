import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/day_watch.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/shared/launch/entrance_reveal.dart';

import '../grid/home_grid_controller.dart';
import '../home_anchors.dart';
import '../home_dim.dart';
import 'home_header_actions.dart';
import 'home_header_layout.dart';
import 'home_streak.dart';
import 'home_streak_entrance.dart';

const _fadeDistance = 48.0;

// the avatar and the air before it
const _avatarRoom = 44.0;
const _row = 48.0;

class HomeHeader extends StatefulWidget {
  const HomeHeader({
    super.key,
    required this.controller,
    required this.anchors,
    required this.layout,
    required this.sideInset,
    required this.streakCount,
    required this.studiedOn,
    required this.onAdd,
    this.clock = DateTime.now,
  });

  final HomeGridController controller;
  final HomeAnchors anchors;
  final HomeHeaderLayout layout;
  final double sideInset;
  final int streakCount;
  final bool Function(DateTime day) studiedOn;
  final VoidCallback onAdd;
  final DateTime Function() clock;

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> with DayWatch {
  @override
  DateTime Function() get clock => widget.clock;

  @override
  void onNewDay() {
    context.read<AppState>().refreshDay();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final today = clock().startOfDay;
    final hasToday = context.select<AppState, bool>(
      (_) => widget.studiedOn(today),
    );
    final data = HomeStreakData(
      count: widget.streakCount,
      hasToday: hasToday,
      today: today,
    );
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => TweenAnimationBuilder<double>(
        tween: Tween(end: widget.controller.isEditing ? 1 : 0),
        duration: NumerMotion.of(context, NumerMotion.base),
        curve: NumerMotion.enter,
        builder: (context, held, _) => SliverPersistentHeader(
          pinned: true,
          delegate: _HeaderDelegate(
            layout: widget.layout,
            sideInset: widget.sideInset,
            controller: widget.controller,
            anchors: widget.anchors,
            onAdd: widget.onAdd,
            held: held,
            data: data,
          ),
        ),
      ),
    );
  }
}

class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  const _HeaderDelegate({
    required this.layout,
    required this.sideInset,
    required this.controller,
    required this.anchors,
    required this.onAdd,
    required this.held,
    required this.data,
  });

  final HomeHeaderLayout layout;
  final double sideInset;
  final HomeGridController controller;
  final HomeAnchors anchors;
  final VoidCallback onAdd;

  // 0 leaves with the page, 1 keeps plus and done on screen
  final double held;
  final HomeStreakData data;

  @override
  double get maxExtent => layout.maxExtent;
  @override
  double get minExtent => mix(layout.statusBar, layout.editingExtent, held);

  // built again only by its parent, which rebuilds when any of this changes
  @override
  bool shouldRebuild(_HeaderDelegate old) => true;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final gone = (shrinkOffset / _fadeDistance).clamp(0.0, 1.0);
    final scheme = Theme.of(context).colorScheme;
    return MediaQuery.withClampedTextScaling(
      minScaleFactor: layout.textScale,
      maxScaleFactor: layout.textScale,
      child: HomeDimArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: scheme.surface),
            EntranceReveal.header(child: _content(context, shrinkOffset, gone)),
            _hairline(scheme, gone * held),
            HomeDim(controller: controller),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, double offset, double gone) => Stack(
    fit: StackFit.expand,
    children: [
      Positioned(
        left: sideInset,
        right: sideInset,
        top: -offset,
        height: layout.statusBar + _row,
        child: FadeTransition(
          opacity: AlwaysStoppedAnimation(1 - gone),
          child: Padding(
            padding: EdgeInsets.only(top: layout.statusBar, right: _avatarRoom),
            child: LayoutBuilder(
              // both shrink together where they do not fit
              builder: (context, box) => FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: box.maxWidth),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: NumerSpace.md,
                    children: [_date(context), _streak()],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      Positioned(
        right: sideInset - NumerSpace.sm,
        top: layout.statusBar - offset * (1 - held),
        child: FadeTransition(
          opacity: AlwaysStoppedAnimation(1 - gone * (1 - held)),
          child: HomeHeaderActions(
            controller: controller,
            anchors: anchors,
            onAdd: onAdd,
          ),
        ),
      ),
    ],
  );

  Widget _date(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    return Text(
      DateFormat.MMMEd(locale).format(data.today),
      maxLines: 1,
      style: context.text.pageTitle,
    );
  }

  // plus and done take its place while home is edited
  Widget _streak() => FadeTransition(
    opacity: AlwaysStoppedAnimation(1 - held),
    child: HomeStreakEntrance(
      builder: (context, shown) =>
          HomeStreak(data: data, presence: layout.streak, shown: shown),
    ),
  );

  Widget _hairline(ColorScheme scheme, double alpha) => Align(
    alignment: Alignment.bottomCenter,
    child: SizedBox(
      width: double.infinity,
      height: 1,
      child: ColoredBox(color: scheme.outlineVariant.withValues(alpha: alpha)),
    ),
  );
}
