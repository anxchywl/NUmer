import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/courses/course_order.dart';
import 'package:numer_app/features/courses/courses.dart';

import '../home/home_fakes.dart' show course;

// moves as the app state does, the new index still counts the moved one
List<String> _moved(String all, String shown, int from, int to) {
  final courses = [for (final id in all.split('')) course(id, id)];
  final visible = [for (final id in shown.split('')) course(id, id)];
  final (oldIndex, newIndex) = reorderInAll(courses, visible, from, to);
  final next = <Course>[...courses];
  final dragged = next.removeAt(oldIndex);
  next.insert(newIndex > oldIndex ? newIndex - 1 : newIndex, dragged);
  return [for (final course in next) course.id];
}

void main() {
  test('without hidden courses the indexes stay the same', () {
    expect(_moved('abc', 'abc', 0, 3), ['b', 'c', 'a']);
    expect(_moved('abc', 'abc', 2, 0), ['c', 'a', 'b']);
    expect(_moved('abc', 'abc', 0, 2), ['b', 'a', 'c']);
  });

  // x and y are hidden
  test('a course lands right beside the shown one it was dropped on', () {
    expect(_moved('axbyc', 'abc', 0, 2), ['x', 'b', 'a', 'y', 'c']);
    expect(_moved('axbyc', 'abc', 2, 1), ['a', 'x', 'c', 'b', 'y']);
    expect(_moved('axbyc', 'abc', 2, 0), ['c', 'a', 'x', 'b', 'y']);
    expect(_moved('axbyc', 'abc', 0, 3), ['x', 'b', 'y', 'c', 'a']);
  });

  test('hidden courses at both ends keep their order', () {
    expect(_moved('xaby', 'ab', 0, 2), ['x', 'b', 'a', 'y']);
    expect(_moved('xaby', 'ab', 1, 0), ['x', 'b', 'a', 'y']);
  });
}
