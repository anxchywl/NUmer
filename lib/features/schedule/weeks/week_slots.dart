import 'package:flutter/foundation.dart';

import '../data/class_timetable.dart';

typedef PartId = ({String code, String kind});

// sections of one part at the same time are one choice on the week
@immutable
class ClassSpot {
  const ClassSpot(this.sections);

  // those with seats first
  final List<ClassSection> sections;

  List<ClassMeet> get meets => sections.first.meets;

  bool get isFull => sections.every((section) => section.isFull);

  bool has(String? sectionId) =>
      sections.any((section) => section.id == sectionId);
}

@immutable
class WeekSlot {
  const WeekSlot({required this.id, required this.spots});

  factory WeekSlot.of(String code, ClassPart part) {
    final spots = <List<ClassSection>>[];
    for (final section in part.sections) {
      final same = spots.where((spot) => _isAtOnce(spot.first, section));
      if (same.isEmpty) {
        spots.add([section]);
      } else {
        same.first.add(section);
      }
    }
    return WeekSlot(
      id: (code: code, kind: part.kind),
      spots: [
        for (final spot in spots)
          ClassSpot([
            ...spot.where((section) => !section.isFull),
            ...spot.where((section) => section.isFull),
          ]),
      ],
    );
  }

  final PartId id;
  final List<ClassSpot> spots;

  int? spotOf(String? sectionId) {
    final at = spots.indexWhere((spot) => spot.has(sectionId));
    return at < 0 ? null : at;
  }
}

bool _isAtOnce(ClassSection a, ClassSection b) =>
    a.meets.length == b.meets.length &&
    a.meets.every((meet) => b.meets.any(meet.isAtTimeOf));

bool spotsClash(ClassSpot a, ClassSpot b) =>
    a.meets.any((meet) => b.meets.any(meet.overlaps));
