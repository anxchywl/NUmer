import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:numer_app/core/campus/campus_time.dart';
import 'package:numer_app/features/rooms/rooms.dart';
import 'package:numer_app/features/schedule/schedule.dart';

import 'sample_state.dart';

// an autumn with the courses of a first year
const _term = '825';

class TourTimetable implements ClassTimetableSource {
  const TourTimetable(this.now);
  final DateTime now;

  static Future<DateTime> clock(DateTime now) async {
    final timetable = await TourTimetable(now).saved();
    final term = timetable.termOf(_term) ?? timetable.terms.first;
    final day = campusTime(now).day;
    final last = term.to.subtract(const Duration(days: 14));
    final shown = day.isBefore(term.from)
        ? term.from
        : day.isAfter(last)
        ? last
        : day;
    // early on a Monday, so no class of the week is over yet
    return shown.subtract(Duration(days: shown.weekday - 1, hours: -3));
  }

  @override
  Future<ClassTimetable> saved() async {
    final json =
        jsonDecode(await rootBundle.loadString('assets/schedule/classes.json'))
            as Map<String, dynamic>;
    for (final term in json['terms'] as List) {
      for (final course in (term as Map)['courses'] as List) {
        for (final group in (course as Map)['groups'] as List) {
          (group as List)[1] = [
            for (final section in group[1] as List)
              _example(section as List<dynamic>),
          ];
        }
      }
    }
    return ClassTimetable.parse(jsonEncode(json), checkedAt: now);
  }

  // an example names no real teacher and always has seats
  static List<dynamic> _example(List<dynamic> section) => [
    section[0],
    section[1],
    '',
    0,
    section[4],
  ];

  @override
  Future<ClassTimetable?> latest() async => null;

  @override
  Future<CourseRulebook> rules() async => CourseRulebook.parse(
    await rootBundle.loadString('assets/schedule/requirements.json'),
  );
}

class TourClassPlans extends ChangeNotifier implements ClassPlanStore {
  final _saved = <String, List<ClassPick>>{
    _term: _week(math: '1R', lab: '24PLb', physics: '7R', history: '12S'),
    '$_term~2': _week(math: '4R', lab: '9PLb', physics: '13R', history: '5S'),
  };
  String _shown = _term;

  static List<ClassPick> _week({
    required String math,
    required String lab,
    required String physics,
    required String history,
  }) => [
    ClassPick(code: tourMath, color: 0, sections: {'L': '1L', 'R': math}),
    ClassPick(
      code: 'PHYS 161',
      color: 1,
      sections: {'L': '2L', 'PLb': lab, 'R': physics},
    ),
    const ClassPick(
      code: 'CSCI 151',
      color: 2,
      sections: {'L': '2L', 'CLb': '3CLb'},
    ),
    ClassPick(code: 'HST 100', color: 3, sections: {'L': '1L', 'S': history}),
  ];

  @override
  List<String> idsOf(String termId) => termId == _term ? [..._saved.keys] : [];

  @override
  String? selectedOf(String termId) => termId == _term ? _shown : null;

  @override
  Future<void> select(String termId, String id) async {
    _shown = id;
    notifyListeners();
  }

  @override
  List<ClassPick> picksOf(String id) => _saved[id] ?? const [];

  @override
  Future<void> save(String id, List<ClassPick> picks) async {
    _saved[id] = List.unmodifiable(picks);
    notifyListeners();
  }

  // the guide only switches between the two weeks
  @override
  Future<String?> add(
    String termId,
    List<ClassPick> picks, {
    String name = '',
  }) async => null;

  @override
  String nameOf(String id) => '';

  @override
  Future<void> rename(String id, String name) async {}

  @override
  Future<void> remove(String termId, String id) async {}
}

class TourRooms implements RoomScheduleSource {
  const TourRooms(this.now);
  final DateTime now;

  // a morning with classes, whatever day it is
  static Future<DateTime> clock(DateTime now) async {
    final today = campusTime(now).day;
    final schedule = await TourRooms(now).saved();
    final day = schedule.nextClassDay(today) ?? today;
    return DateTime.utc(day.year, day.month, day.day, 5);
  }

  @override
  Future<RoomSchedule> saved() async => RoomSchedule.parse(
    await rootBundle.loadString('assets/rooms/schedule.json'),
    checkedAt: now,
  );

  @override
  Future<RoomSchedule?> latest() async => null;
}
