import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/day_watch.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/shared/launch/entrance_reveal.dart';

import '../grid/home_grid_controller.dart';
import '../home_anchors.dart';
import '../home_dim.dart';
import 'home_date.dart';
import 'home_header_actions.dart';
import 'home_header_layout.dart';

const _fadeDistance = 48.0;

// the avatar with its ring and the air before it
const _avatarRoom = 52.0;
const _row = 48.0;

class HomeHeader extends StatefulWidget {
  const HomeHeader({
    super.key,
    required this.controller,
    required this.anchors,
    required this.layout,
    required this.sideInset,
    required this.onAdd,
    this.clock = DateTime.now,
  });

  final HomeGridController controller;
  final HomeAnchors anchors;
  final HomeHeaderLayout layout;
  final double sideInset;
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
            today: today,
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
    required this.today,
  });

  final HomeHeaderLayout layout;
  final double sideInset;
  final HomeGridController controller;
  final HomeAnchors anchors;
  final VoidCallback onAdd;

  // 0 leaves with the page, 1 keeps plus and done on screen
  final double held;
  final DateTime today;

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
        top: layout.top - offset,
        height: _row,
        child: FadeTransition(
          opacity: AlwaysStoppedAnimation(1 - gone),
          child: Padding(
            padding: const EdgeInsets.only(right: _avatarRoom),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: HomeDate(today: today),
              ),
            ),
          ),
        ),
      ),
      Positioned(
        right: sideInset - NumerSpace.sm,
        top: layout.top - offset * (1 - held),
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

  Widget _hairline(ColorScheme scheme, double alpha) => Align(
    alignment: Alignment.bottomCenter,
    child: SizedBox(
      width: double.infinity,
      height: 1,
      child: ColoredBox(color: scheme.outlineVariant.withValues(alpha: alpha)),
    ),
  );
}
