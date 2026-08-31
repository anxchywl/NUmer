import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/sessions/sessions.dart';

// what stands under the name of a course, as high as its timer unless it is only a few buttons
class CourseBody extends StatelessWidget {
  const CourseBody({
    super.key,
    required this.course,
    this.isCentred = false,
    this.isShort = false,
    this.instead,
  });

  final Course course;

  // otherwise it fills the whole height itself
  final bool isCentred;

  // the sheet shrinks to what stands instead of the timer, if anything does
  final bool isShort;

  // takes the place of the timer and scrolls once it is higher
  final Widget? instead;

  @override
  Widget build(BuildContext context) {
    final instead = this.instead;
    final isAway = instead != null;
    final isShort = isAway && this.isShort;
    final duration = NumerMotion.of(context, NumerMotion.slow);
    return Stack(
      children: [
        // it stays to keep what was entered in it, and mostly the height
        _layer(
          givesHeight: !isShort,
          child: AnimatedOpacity(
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
        ),
        _layer(
          givesHeight: isShort,
          bottom: 0,
          child: AnimatedSwitcher(
            duration: duration,
            switchInCurve: NumerMotion.enter,
            switchOutCurve: NumerMotion.enter.flipped,
            // what leaves takes the size of what comes, on its own it has no limit
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [
                for (final child in previous)
                  Positioned.fill(
                    key: child.key,
                    child: IgnorePointer(child: child),
                  ),
                ?current,
              ],
            ),
            child: isAway
                ? KeyedSubtree(
                    key: ValueKey((instead.key, isShort)),
                    child: isShort ? instead : _fill(instead),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  // one kind of widget for both, so the timer keeps its state
  Widget _layer({
    required bool givesHeight,
    required Widget child,
    double? bottom,
  }) => Positioned(
    top: givesHeight ? null : 0,
    left: givesHeight ? null : 0,
    right: givesHeight ? null : 0,
    bottom: givesHeight ? null : bottom,
    child: child,
  );

  Widget _fill(Widget child) => LayoutBuilder(
    builder: (context, box) => NumerSheetScroll(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: box.maxWidth,
          minHeight: box.maxHeight,
        ),
        child: isCentred ? Center(child: child) : child,
      ),
    ),
  );
}
