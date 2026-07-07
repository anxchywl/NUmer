import 'course.dart';

// where the whole list moves a course that was dragged among the shown ones
// it lands next to the shown course it was dropped on, hidden ones keep their order
(int, int) reorderInAll(
  List<Course> all,
  List<Course> shown,
  int oldIndex,
  int newIndex,
) {
  int placeOf(int index) =>
      all.indexWhere((course) => course.id == shown[index].id);
  final from = placeOf(oldIndex);
  // like the list itself, the new index still counts the dragged course
  if (newIndex > oldIndex) return (from, placeOf(newIndex - 1) + 1);
  return (from, placeOf(newIndex));
}
