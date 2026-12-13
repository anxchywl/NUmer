import 'package:flutter/foundation.dart';

// what stands in the place of the course while something in it is changed
@immutable
sealed class CourseStep {
  const CourseStep();
}

class EditStep extends CourseStep {
  const EditStep();
}

// opened from the edit form and leads back to it
class GoalStep extends CourseStep {
  const GoalStep();
}

// opened from the edit form as well
class SemesterStep extends CourseStep {
  const SemesterStep();
}

class LettersStep extends CourseStep {
  const LettersStep();
}

class SyllabusStep extends CourseStep {
  const SyllabusStep();
}

class ReviewStep extends CourseStep {
  const ReviewStep();
}

class MarkStep extends CourseStep {
  const MarkStep(this.itemId);

  final String itemId;
}

class WorkStep extends CourseStep {
  const WorkStep({this.itemId, this.isDraft = false});

  // null for a new assignment
  final String? itemId;

  // it belongs to a list from a file that is not saved yet
  final bool isDraft;
}
