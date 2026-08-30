import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/courses/courses.dart';

const _height = 72.0;
const _part = 0.8;
const _smaller = 0.08;
const _tint = 0.2;
const _paleTint = 0.09;
const _dot = 28.0;

// enough turns back before the first page of an endless row
const _laps = 1000;

// a row to swipe, the chosen course in the middle and its neighbours beside it
class CourseCards extends StatefulWidget {
  const CourseCards({
    super.key,
    required this.courses,
    required this.chosen,
    required this.onChoose,
  });

  final List<Course> courses;
  final Course chosen;
  final ValueChanged<Course> onChoose;

  @override
  State<CourseCards> createState() => _CourseCardsState();
}

class _CourseCardsState extends State<CourseCards> {
  late PageController _pages = _controller();

  PageController _controller() => PageController(
    initialPage: widget.courses.length * _laps + _chosenIndex,
    viewportFraction: _part,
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
  void didUpdateWidget(CourseCards oldWidget) {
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

  void _turnTo(int page) {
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

  void _turn(int by) => _turnTo(_page.round() + by);

  @override
  Widget build(BuildContext context) {
    final courses = widget.courses;
    if (courses.length == 1) {
      return SizedBox(
        height: _height,
        child: _CourseCard(course: courses.single, away: 0),
      );
    }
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
      child: SizedBox(
        height: _height,
        child: PageView.builder(
          key: ObjectKey(_pages),
          controller: _pages,
          // runs on to the edges of the sheet
          clipBehavior: Clip.none,
          onPageChanged: (page) {
            HapticFeedback.selectionClick();
            widget.onChoose(_courseAt(page));
          },
          itemBuilder: (_, page) => AnimatedBuilder(
            animation: _pages,
            builder: (_, _) => _placed(page),
          ),
        ),
      ),
    );
  }

  // a tapped neighbour comes to the middle, the middle one makes way
  Widget _placed(int page) {
    final away = (page - _page).abs().clamp(0.0, 1.0);
    return Transform.scale(
      scale: 1 - away * _smaller,
      child: NumerPressable(
        onTap: () => page == _page.round() ? _turn(1) : _turnTo(page),
        child: _CourseCard(course: _courseAt(page), away: away),
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.away});

  final Course course;

  // 0 in the middle, 1 for a neighbour
  final double away;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: course.color.withValues(alpha: _tint + (_paleTint - _tint) * away),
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
