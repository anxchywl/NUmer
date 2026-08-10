import 'dart:math';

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
import 'studied_days.dart';

class HomeHeader extends StatefulWidget {
  const HomeHeader({
    super.key,
    required this.controller,
    required this.anchors,
    required this.layout,
    required this.sideInset,
    required this.studiedDays,
    required this.onAdd,
    this.clock = DateTime.now,
  });

  final HomeGridController controller;
  final HomeAnchors anchors;
  final HomeHeaderLayout layout;
  final double sideInset;
  final int Function(DateTime today) studiedDays;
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
    final (count, studied) = context.select<AppState, (int, int)>(
      (state) => (state.streakCount, widget.studiedDays(today)),
    );
    return SliverPersistentHeader(
      pinned: true,
      delegate: _HeaderDelegate(
        layout: widget.layout,
        sideInset: widget.sideInset,
        controller: widget.controller,
        anchors: widget.anchors,
        onAdd: widget.onAdd,
        data: HomeStreakData(
          count: count,
          // the same source as the dots, so the two always agree
          hasToday: studiedDaysAgo(studied, 0),
          studied: studied,
          today: today,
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
    required this.data,
  });

  final HomeHeaderLayout layout;
  final double sideInset;
  final HomeGridController controller;
  final HomeAnchors anchors;
  final VoidCallback onAdd;
  final HomeStreakData data;

  @override
  double get maxExtent => layout.maxExtent;
  @override
  double get minExtent => layout.minExtent;

  // built again only by its parent, which rebuilds when any of this changes
  @override
  bool shouldRebuild(_HeaderDelegate old) => true;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final progress = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    final scheme = Theme.of(context).colorScheme;
    return MediaQuery.withClampedTextScaling(
      minScaleFactor: layout.textScale,
      maxScaleFactor: layout.textScale,
      child: HomeDimArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: scheme.surface),
            EntranceReveal.header(child: _content(context, progress)),
            _hairline(scheme, progress),
            HomeDim(controller: controller),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, double progress) => Stack(
    fit: StackFit.expand,
    children: [
      Padding(
        padding: EdgeInsets.symmetric(horizontal: sideInset),
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            clipBehavior: Clip.none,
            children: [
              _date(context, progress),
              Positioned.fill(
                child: HomeStreakEntrance(
                  builder: (context, shown) => HomeStreak(
                    anchor: anchors.streak,
                    controller: controller,
                    data: data,
                    layout: layout,
                    progress: progress,
                    width: box.maxWidth,
                    shown: shown,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      Positioned(
        right: sideInset - NumerSpace.sm,
        // without a status bar there is no room to rise into
        top: max(0, layout.barCentre - 24 - 15 * (1 - progress)),
        child: HomeHeaderActions(
          controller: controller,
          anchors: anchors,
          onAdd: onAdd,
        ),
      ),
    ],
  );

  Widget _date(BuildContext context, double progress) {
    final locale = Localizations.localeOf(context).toString();
    return Positioned(
      left: 0,
      top: layout.y(4) - 6 * progress,
      child: FadeTransition(
        opacity: AlwaysStoppedAnimation(homeHeaderFade(progress, 2.5)),
        child: Text(
          DateFormat.MMMEd(locale).format(data.today),
          style: context.text.label,
        ),
      ),
    );
  }

  Widget _hairline(ColorScheme scheme, double progress) => Align(
    alignment: Alignment.bottomCenter,
    child: SizedBox(
      width: double.infinity,
      height: 1,
      child: ColoredBox(
        color: scheme.outlineVariant.withValues(
          alpha: ((progress - 0.85) / 0.15).clamp(0.0, 1.0),
        ),
      ),
    ),
  );
}
