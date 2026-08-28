import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/courses/courses.dart';

const _height = 164.0;
const _part = 0.68;
const _dot = 32.0;

// the chosen course is in the middle, the next ones look out above and below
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
    initialPage: _indexIn(widget.courses),
    viewportFraction: _part,
    keepPage: false,
  );

  int _indexIn(List<Course> courses) =>
      courses.indexWhere((course) => course.id == widget.chosen.id);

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

  void _turnTo(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(index);
      return;
    }
    _pages.animateToPage(
      index,
      duration: NumerMotion.slow,
      curve: NumerMotion.enter,
    );
  }

  @override
  Widget build(BuildContext context) {
    final courses = widget.courses;
    if (courses.length == 1) {
      return SizedBox(
        height: _height * _part,
        child: _CourseCard(course: courses.single, isChosen: true),
      );
    }
    return SizedBox(
      height: _height,
      child: PageView.builder(
        controller: _pages,
        scrollDirection: Axis.vertical,
        itemCount: courses.length,
        onPageChanged: (index) {
          HapticFeedback.selectionClick();
          widget.onChoose(courses[index]);
        },
        itemBuilder: (context, index) => _CourseCard(
          course: courses[index],
          isChosen: courses[index].id == widget.chosen.id,
          onTap: () => _turnTo(index),
        ),
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, required this.isChosen, this.onTap});

  final Course course;
  final bool isChosen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final duration = NumerMotion.of(context, NumerMotion.base);
    return AnimatedScale(
      duration: duration,
      curve: NumerMotion.enter,
      scale: isChosen ? 1 : 0.95,
      child: AnimatedOpacity(
        duration: duration,
        opacity: isChosen ? 1 : 0.6,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: NumerSpace.sm),
          child: NumerPressable(
            selected: isChosen,
            onTap: onTap,
            child: _face(context, duration),
          ),
        ),
      ),
    );
  }

  Widget _face(BuildContext context, Duration duration) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: duration,
      padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(NumerRadius.lg),
        border: Border.all(
          color: isChosen
              ? scheme.primary.withValues(alpha: 0.4)
              : scheme.outlineVariant,
        ),
      ),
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
              style: context.text.itemStrong,
            ),
          ),
        ],
      ),
    );
  }
}
