import 'package:flutter/material.dart';

import 'package:numer_app/features/courses/courses.dart';

// the grade of one course and the marked work it comes from
class CourseGradesSection extends StatelessWidget {
  const CourseGradesSection({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
