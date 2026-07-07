import 'package:flutter/material.dart';

import 'package:numer_app/features/courses/courses.dart';

// the timer, stopwatch and pomodoro of one course, as a block on its page
class CourseTimerCard extends StatelessWidget {
  const CourseTimerCard({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
