import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import '../weeks/week_builder.dart';
import 'class_colors.dart';
import 'day_classes.dart';

// the courses of the week in one swipable line, each over its colour
class CourseLine extends StatefulWidget {
  const CourseLine({
    super.key,
    required this.courses,
    required this.selected,
    required this.onSelect,
  });

  final List<BuiltCourse> courses;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  State<CourseLine> createState() => _CourseLineState();
}

class _CourseLineState extends State<CourseLine> {
  final _chosen = GlobalKey();

  @override
  void didUpdateWidget(CourseLine old) {
    super.didUpdateWidget(old);
    if (old.selected == widget.selected) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chosen = _chosen.currentContext;
      if (!mounted || chosen == null) return;
      Scrollable.ensureVisible(
        chosen,
        alignment: 0.5,
        duration: NumerMotion.of(context, NumerMotion.slow),
        curve: NumerMotion.enter,
      );
    });
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(
      horizontal: scheduleSide - NumerSpace.sm,
    ),
    child: Row(
      spacing: NumerSpace.sm,
      children: [
        for (final (:course, :color) in widget.courses)
          NumerWordChoice(
            key: course.code == widget.selected ? _chosen : null,
            label: course.code,
            color: ClassColor(context, color).full,
            resting: 0.35,
            isSelected: course.code == widget.selected,
            onTap: () => widget.onSelect(course.code),
          ),
      ],
    ),
  );
}
