import 'package:flutter/foundation.dart';

import '../data/class_plan.dart';
import '../data/class_timetable.dart';
import 'week_slots.dart';
import 'week_solver.dart';

typedef BuiltCourse = ({ClassCourse course, int color});

typedef BuiltClass = ({
  PartId id,
  ClassSpot spot,
  ClassSection section,
  int color,
});

// the courses being put together, their weeks and what the user holds in place
class WeekBuilder extends ChangeNotifier {
  WeekBuilder(this._term, this.saved) {
    start();
  }

  ClassTerm _term;
  List<ClassPick> saved;
  var _courses = <BuiltCourse>[];

  // chosen before and not in the timetable now, they wait to come back or be removed
  var _gone = <ClassPick>[];
  final _kept = <PartId>{};

  // the section picked for a part, also the one a saved week had
  final _sections = <PartId, String>{};
  WeekSolver _solver = WeekSolver(const []);
  var _weeks = <Week>[];
  var _at = 0;
  WeekWay? _way;
  PartId? _part;
  var _open = <int>{};

  ClassTerm get term => _term;
  List<BuiltCourse> get courses => List.unmodifiable(_courses);

  List<String> get gone => [for (final pick in _gone) pick.code];

  // null while the saved week leads
  WeekWay? get way => _way;
  PartId? get part => _part;
  int get at => _at;
  int get count => _weeks.length;
  bool get hasWeek => _weeks.isNotEmpty;

  void start() {
    _sections.clear();
    _kept.clear();
    _way = null;
    _part = null;
    _take(saved);
    _build(near: _savedWeek);
  }

  void _take(List<ClassPick> picks) {
    _courses = [];
    _gone = [];
    for (final pick in picks) {
      final course = _term.courseOf(pick.code);
      if (course == null) {
        _gone.add(pick);
        continue;
      }
      _courses.add((course: course, color: pick.color));
      for (final part in course.parts) {
        final section = pick.sections[part.kind];
        if (section != null) {
          _sections[(code: course.code, kind: part.kind)] = section;
        }
      }
    }
  }

  // the week was saved, here or on another device, a draft stays open
  void adopt(List<ClassPick> picks) {
    if (listEquals(picks, saved)) return;
    final isDraft = canSave;
    saved = picks;
    if (!isDraft) start();
    notifyListeners();
  }

  // the timetable of today, seats and times may have changed
  void follow(ClassTerm term) {
    if (identical(term, _term)) return;
    final now = picks;
    _term = term;
    _take(now);
    final parts = {for (final slot in _slotsOf(_courses)) slot.id};
    _kept.removeWhere((id) => !parts.contains(id));
    if (!parts.contains(_part)) _part = null;
    _build(near: _savedWeek);
    notifyListeners();
  }

  bool has(String code) => _courses.any((built) => built.course.code == code);

  void add(ClassCourse course) {
    if (has(course.code)) return;
    final used = {
      for (final built in _courses) built.color,
      for (final pick in _gone) pick.color,
    };
    var color = 0;
    while (used.contains(color)) {
      color++;
    }
    _change(() => _courses.add((course: course, color: color)));
  }

  void remove(String code) => _change(() {
    _courses.removeWhere((built) => built.course.code == code);
    _gone.removeWhere((pick) => pick.code == code);
    _kept.removeWhere((id) => id.code == code);
    _sections.removeWhere((id, _) => id.code == code);
    if (_part?.code == code) _part = null;
  });

  void _change(VoidCallback change) {
    final now = _chosenIds();
    change();
    // once a week is saved its classes stay where they are while they can
    final isStaying = saved.isNotEmpty && _way == null;
    if (isStaying) {
      for (final MapEntry(:key, :value) in now.entries) {
        if (has(key.code)) _sections[key] = value;
      }
    }
    _build(near: isStaying ? _savedWeek : null);
    notifyListeners();
  }

  void choose(WeekWay way) {
    _way = way;
    _build();
    notifyListeners();
  }

  void turn(int step) {
    final next = _at + step;
    if (next < 0 || next >= _weeks.length) return;
    _at = next;
    notifyListeners();
  }

  // null leaves the part and shows whole weeks again
  void openPart(PartId? id) {
    _part = id;
    _readOpen();
    notifyListeners();
  }

  bool isKept(PartId id) => _kept.contains(id);

  void toggleKept(PartId id) {
    final now = classes.where((one) => one.id == id).firstOrNull;
    if (now == null) return;
    final week = _weeks[_at];
    if (_kept.remove(id)) {
      _build(near: week);
    } else {
      _sections[id] = now.section.id;
      _kept.add(id);
      _build(near: week);
    }
    notifyListeners();
  }

  // the class goes there and stays, the others move only where they must
  void moveTo(int spot) {
    final id = _part;
    if (id == null) return;
    final slot = _slotOf(id);
    _sections[id] = _solver.slots[slot].spots[spot].sections.first.id;
    _kept.add(id);
    final near = _weeks.isEmpty ? null : [..._weeks[_at]];
    near?[slot] = spot;
    _build(near: near);
    notifyListeners();
  }

  // another section at the same time
  void turnSection(int step) {
    final id = _part;
    final now = classes.where((one) => one.id == id).firstOrNull;
    if (id == null || now == null) return;
    final all = now.spot.sections;
    final next = (all.indexOf(now.section) + step) % all.length;
    _sections[id] = all[next].id;
    notifyListeners();
  }

  // those shown, without a week only what is held
  List<BuiltClass> get classes => [
    for (final (index, slot) in _solver.slots.indexed)
      if (_spotIn(index) case final spot?)
        (
          id: slot.id,
          spot: slot.spots[spot],
          section: _sectionOf(slot, spot),
          color: _colorOf(slot.id.code),
        ),
  ];

  bool hasChoice(PartId id) => _solver.slots[_slotOf(id)].spots.length > 1;

  // where the opened part could go, the time it has now left out
  List<({int index, ClassSpot spot})> get openSpots {
    final id = _part;
    if (id == null) return const [];
    final slot = _slotOf(id);
    final now = _spotIn(slot);
    return [
      for (final (index, spot) in _solver.slots[slot].spots.indexed)
        if (index != now && _open.contains(index)) (index: index, spot: spot),
    ];
  }

  int get fullCount => classes.where((one) => one.section.isFull).length;

  // the courses without any of which the rest would fit
  List<String> get inTheWay {
    if (hasWeek || _courses.length < 2) return const [];
    return [
      for (final built in _courses)
        if (WeekSolver(
          _slotsOf([
            for (final other in _courses)
              if (other != built) other,
          ]),
        ).hasAny())
          built.course.code,
    ];
  }

  List<ClassPick> get picks {
    final ids = _chosenIds();
    return [
      for (final (:course, :color) in _courses)
        ClassPick(
          code: course.code,
          color: color,
          sections: {
            for (final part in course.parts)
              part.kind: ?ids[(code: course.code, kind: part.kind)],
          },
        ),
      ..._gone,
    ];
  }

  bool get canSave =>
      (hasWeek || _courses.isEmpty) && !setEquals({...picks}, {...saved});

  int _colorOf(String code) =>
      _courses.firstWhere((built) => built.course.code == code).color;

  int _slotOf(PartId id) => _solver.slots.indexWhere((slot) => slot.id == id);

  int? _spotIn(int slot) {
    if (_weeks.isNotEmpty) return _weeks[_at][slot];
    final id = _solver.slots[slot].id;
    return _kept.contains(id)
        ? _solver.slots[slot].spotOf(_sections[id])
        : null;
  }

  ClassSection _sectionOf(WeekSlot slot, int spot) {
    final sections = slot.spots[spot].sections;
    final id = _sections[slot.id];
    return sections.where((section) => section.id == id).firstOrNull ??
        sections.first;
  }

  Map<PartId, String> _chosenIds() => {
    for (final one in classes) one.id: one.section.id,
  };

  static List<WeekSlot> _slotsOf(List<BuiltCourse> courses) => [
    for (final (:course, color: _) in courses)
      for (final part in course.parts)
        if (part.sections.isNotEmpty) WeekSlot.of(course.code, part),
  ];

  Map<int, int> get _locks => {
    for (final id in _kept)
      _slotOf(id): ?_solver.slots[_slotOf(id)].spotOf(_sections[id]),
  };

  // by the sections remembered, unknown ones may go anywhere
  Week get _savedWeek => [
    for (final slot in _slotsOf(_courses))
      slot.spotOf(_sections[slot.id]) ?? -1,
  ];

  void _build({Week? near}) {
    _solver = WeekSolver(_slotsOf(_courses));
    _kept.removeWhere(
      (id) => _solver.slots[_slotOf(id)].spotOf(_sections[id]) == null,
    );
    _weeks = _solver.solve(
      way: _way ?? WeekWay.fewerDays,
      locks: _locks,
      near: near,
    );
    _at = 0;
    _readOpen();
  }

  void _readOpen() {
    final id = _part;
    if (id == null) {
      _open = {};
      return;
    }
    final slot = _slotOf(id);
    _open = _solver.open(slot, locks: _locks..remove(slot));
  }
}
