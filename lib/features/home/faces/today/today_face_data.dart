import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../parts/face_ring.dart';

@immutable
class TodayCourse {
  const TodayCourse({
    required this.id,
    required this.name,
    required this.color,
    required this.seconds,
  });

  final String id;
  final String name;
  final Color color;
  final int seconds;
}

@immutable
class TodaySession {
  const TodaySession({required this.courseName, required this.shown});

  final String courseName;

  // what the session clock reads at this moment
  final Duration Function() shown;
}

@immutable
class TodayFaceData {
  const TodayFaceData({
    required this.studied,
    required this.goalSeconds,
    required this.hasCourses,
    this.session,
  });

  // courses with time today, the longest first
  final List<TodayCourse> studied;
  final int goalSeconds;
  final bool hasCourses;
  final TodaySession? session;

  int get totalSeconds =>
      studied.fold(0, (total, course) => total + course.seconds);

  bool get isGoalReached => goalSeconds > 0 && totalSeconds >= goalSeconds;

  // round caps reach past both ends of an arc, so each is drawn shorter
  Map<String, RingArc> get arcs {
    final total = totalSeconds;
    if (total == 0) return const {};
    final whole = math.max(goalSeconds, total);
    if (studied.length == 1 && total >= whole) {
      return {studied.single.id: RingArc(0, 1, studied.single.color)};
    }
    final gap = studied.length > 1 ? _gap : 0.0;
    final result = <String, RingArc>{};
    var from = 0.0;
    for (final course in studied) {
      final share = course.seconds / whole;
      final sweep = share - _cap - gap;
      result[course.id] = sweep > 0
          ? RingArc(from + (_cap + gap) / 2, sweep, course.color)
          : RingArc(from + share / 2, 0, course.color);
      from += share;
    }
    return result;
  }
}

// a 10 wide line on a 120 ring, as parts of its circle
const _circle = 2 * math.pi * 55;
const _cap = 10 / _circle;
const _gap = 4 / _circle;
