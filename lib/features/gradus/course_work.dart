import 'dart:math' as math;

import 'package:flutter/foundation.dart';

const double fullWeight = 100;
const double usualMaximum = 100;

// one assignment of a course, without a score it is still to come
@immutable
class WorkItem {
  const WorkItem({
    required this.id,
    required this.name,
    required this.weight,
    this.maximum = usualMaximum,
    this.score,
  });

  // one that is not saved anywhere yet
  WorkItem.fresh({required this.name, required this.weight})
    : id =
          '${DateTime.now().microsecondsSinceEpoch}_'
          '${math.Random().nextInt(1 << 32)}',
      maximum = usualMaximum,
      score = null;

  final String id;
  final String name;
  final double weight;
  final double maximum;
  final double? score;

  WorkItem described(String name, double weight) => WorkItem(
    id: id,
    name: name,
    weight: weight,
    maximum: maximum,
    score: score,
  );

  // null takes the score away
  WorkItem marked(double? score, double maximum) => WorkItem(
    id: id,
    name: name,
    weight: weight,
    maximum: maximum,
    score: score,
  );

  @override
  bool operator ==(Object other) =>
      other is WorkItem &&
      other.id == id &&
      other.name == name &&
      other.weight == weight &&
      other.maximum == maximum &&
      other.score == score;

  @override
  int get hashCode => Object.hash(id, name, weight, maximum, score);
}

// counted in hundredths, so three thirds never miss the full weight
double totalWeight(Iterable<WorkItem> work) =>
    work.fold(0, (sum, item) => sum + (item.weight * 100).round()) / 100;

// nothing is left to come, so the marks are the final grade
bool isFullyMarked(Iterable<WorkItem> work) =>
    work.isNotEmpty &&
    freeWeight(work) <= 0 &&
    work.every((item) => item.score != null);

double freeWeight(Iterable<WorkItem> work) =>
    ((fullWeight - totalWeight(work)) * 100).round() / 100;
