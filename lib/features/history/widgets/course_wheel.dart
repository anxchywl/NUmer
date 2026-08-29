import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/courses/courses.dart';

const _card = 72.0;
const _peek = 10.0;
const _behind = 2;
const _narrower = 0.07;
const _tints = [0.2, 0.13, 0.07];
const _dot = 28.0;

// enough turns back before the first page of an endless deck
const _laps = 1000;

// a deck, the chosen course on top and the edges of the next ones under it
class CourseWheel extends StatefulWidget {
  const CourseWheel({
    super.key,
    required this.courses,
    required this.chosen,
    required this.onChoose,
  });

  final List<Course> courses;
  final Course chosen;
  final ValueChanged<Course> onChoose;

  @override
  State<CourseWheel> createState() => _CourseWheelState();
}

class _CourseWheelState extends State<CourseWheel> {
  late PageController _pages = _controller();

  PageController _controller() => PageController(
    initialPage: widget.courses.length * _laps + _chosenIndex,
    keepPage: false,
  );

  int get _chosenIndex =>
      widget.courses.indexWhere((course) => course.id == widget.chosen.id);

  Course _courseAt(int page) => widget.courses[page % widget.courses.length];

  // the pages have no place yet in the first frame
  double get _page => _pages.hasClients && _pages.position.hasContentDimensions
      ? _pages.page!
      : _pages.initialPage.toDouble();

  // a sync can add, remove or reorder courses while it is open
  @override
  void didUpdateWidget(CourseWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isSame = listEquals(
      [for (final course in oldWidget.courses) course.id],
      [for (final course in widget.courses) course.id],
    );
    if (isSame) return;
    final old = _pages;
    _pages = _controller();
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _turn(int by) {
    final page = _page.round() + by;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(page);
      return;
    }
    _pages.animateToPage(
      page,
      duration: NumerMotion.slow,
      curve: NumerMotion.enter,
    );
  }

  @override
  Widget build(BuildContext context) {
    final courses = widget.courses;
    if (courses.length == 1) {
      return SizedBox(
        height: _card,
        child: _CourseCard(course: courses.single, depth: 0),
      );
    }
    final behind = math.min(_behind, courses.length - 1);
    return Semantics(
      container: true,
      button: true,
      value: widget.chosen.name,
      increasedValue: _courseAt(_chosenIndex + 1).name,
      decreasedValue: _courseAt(_chosenIndex - 1).name,
      onIncrease: () => _turn(1),
      onDecrease: () => _turn(-1),
      onTap: () => _turn(1),
      excludeSemantics: true,
      child: NumerPressable(
        onTap: () => _turn(1),
        child: SizedBox(
          height: _card + _peek * behind,
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              AnimatedBuilder(
                animation: _pages,
                builder: (context, _) => _deck(behind),
              ),
              _swipes(),
            ],
          ),
        ),
      ),
    );
  }

  // empty pages take the swipes, the deck is drawn from where they are
  Widget _swipes() => PageView.builder(
    key: ObjectKey(_pages),
    controller: _pages,
    scrollDirection: Axis.vertical,
    onPageChanged: (page) {
      HapticFeedback.selectionClick();
      widget.onChoose(_courseAt(page));
    },
    itemBuilder: (_, _) => const SizedBox.expand(),
  );

  Widget _deck(int behind) {
    final page = _page;
    final top = page.floor();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (var index = (page + behind).ceil(); index >= top; index--)
          _placed(index, index - page, behind),
      ],
    );
  }

  // the top card leaves upwards while the ones under it come up
  Widget _placed(int index, double depth, int behind) {
    final under = math.max(0.0, depth);
    final shown = depth < 0 ? 1 + depth * 1.6 : behind + 1 - depth;
    return Positioned(
      top: depth < 0 ? depth * _card / 2 : depth * _peek,
      left: 0,
      right: 0,
      height: _card,
      child: FadeTransition(
        opacity: AlwaysStoppedAnimation(shown.clamp(0, 1)),
        child: Transform.scale(
          scale: 1 - under * _narrower,
          alignment: Alignment.bottomCenter,
          child: _CourseCard(course: _courseAt(index), depth: under),
        ),
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.depth});

  final Course course;

  // 0 on top, cards further down are paler
  final double depth;

  double get _tint {
    final above = depth.floor().clamp(0, _tints.length - 1);
    final below = depth.ceil().clamp(0, _tints.length - 1);
    return lerpDouble(_tints[above], _tints[below], depth - depth.floor())!;
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      // opaque, the card under it must not show through
      color: Color.alphaBlend(
        course.color.withValues(alpha: _tint),
        Theme.of(context).colorScheme.surfaceContainerLow,
      ),
      borderRadius: BorderRadius.circular(NumerRadius.lg),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
      child: Row(
        spacing: NumerSpace.md,
        children: [
          Container(
            width: _dot,
            height: _dot,
            decoration: BoxDecoration(
              color: course.color,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              course.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.heading,
            ),
          ),
        ],
      ),
    ),
  );
}
