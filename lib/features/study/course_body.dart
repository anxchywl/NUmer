import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/sessions/sessions.dart';

// what stands under the name of a course, always as high as its timer
class CourseBody extends StatelessWidget {
  const CourseBody({
    super.key,
    required this.course,
    this.place = Alignment.topCenter,
    this.instead,
  });

  final Course course;

  // null for something that spreads over the whole height itself
  final Alignment? place;

  // takes the place of the timer and scrolls once it is higher
  final Widget? instead;

  @override
  Widget build(BuildContext context) {
    final instead = this.instead;
    final isAway = instead != null;
    final duration = NumerMotion.of(context, NumerMotion.slow);
    return Stack(
      children: [
        // it stays to keep the height, and what was entered in it
        AnimatedOpacity(
          duration: duration,
          curve: NumerMotion.enter,
          opacity: isAway ? 0 : 1,
          child: ExcludeFocus(
            excluding: isAway,
            child: ExcludeSemantics(
              excluding: isAway,
              child: IgnorePointer(
                ignoring: isAway,
                child: CourseTimerCard(course: course),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: duration,
            switchInCurve: NumerMotion.enter,
            switchOutCurve: NumerMotion.enter.flipped,
            child: isAway
                ? KeyedSubtree(key: instead.key, child: _fill(instead))
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  Widget _fill(Widget child) => LayoutBuilder(
    builder: (context, box) => NumerSheetScroll(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: box.maxWidth,
          minHeight: box.maxHeight,
        ),
        child: switch (place) {
          final place? => Align(alignment: place, child: child),
          null => child,
        },
      ),
    ),
  );
}
