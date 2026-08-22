import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/word_choice.dart';

import '../models/habit.dart';
import 'habit_form.dart';

const _stub = 0.3;
const _wave = 5;

// studying a chosen course counts for the habit, a plain number cannot follow it
class HabitCourseChoices extends StatefulWidget {
  const HabitCourseChoices({
    super.key,
    required this.form,
    required this.courses,
  });

  final HabitForm form;
  final List<Course> courses;

  @override
  State<HabitCourseChoices> createState() => _HabitCourseChoicesState();
}

class _HabitCourseChoicesState extends State<HabitCourseChoices>
    with SingleTickerProviderStateMixin {
  // waits for the step to slide in, then stretches one line after another
  late final AnimationController _invite = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  // chosen before, they come first and are not lost past the edge
  late final Set<String> _first = {...widget.form.courses};

  List<Course> get _ordered => [
    ...widget.courses.where((course) => _first.contains(course.id)),
    ...widget.courses.where((course) => !_first.contains(course.id)),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_invite.isAnimating || _invite.isCompleted) return;
    if (widget.form.courses.isNotEmpty ||
        MediaQuery.disableAnimationsOf(context)) {
      _invite.value = 1;
    } else {
      _invite.forward();
    }
  }

  @override
  void dispose() {
    _invite.dispose();
    super.dispose();
  }

  double _resting(int index) {
    final turn = (_invite.value * (_wave + 3)).floor() - 3;
    return turn == index && _invite.isAnimating ? 1 : _stub;
  }

  @override
  Widget build(BuildContext context) {
    final form = widget.form;
    if (widget.courses.isEmpty || form.type == HabitType.numeric) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: NumerSpace.md),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            ConstrainedBox(
              // large text wraps and leaves the courses their half
              constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
              child: Text(
                AppLocalizations.of(context)!.habitConnectCourse,
                style: context.text.item,
              ),
            ),
            const SizedBox(width: NumerSpace.md),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: AnimatedBuilder(
                    animation: _invite,
                    builder: (context, _) => Row(
                      children: [
                        for (final (index, course) in _ordered.indexed)
                          _choice(index, course),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _choice(int index, Course course) => WordChoice(
    label: course.name,
    isSelected: widget.form.courses.contains(course.id),
    color: Color(course.colorValue),
    resting: _resting(index),
    onTap: () {
      HapticFeedback.selectionClick();
      widget.form.toggle(widget.form.courses, course.id);
    },
  );
}
