import 'dart:typed_data';

import 'week_slots.dart';

enum WeekWay { fewerDays, mornings, laterStart, fewerGaps }

// a spot for every slot, in the order of the slots
typedef Week = List<int>;

const maxWeeks = 24;

// partial weeks carried from one slot to the next
const _width = 300;
const _maxSteps = 40000;

// a full class weighs more than any order of the week, a kept one more than both
const _fullCost = 1e7;
const _moveCost = 1e9;

// puts weeks without an overlap together, those with free seats first
class WeekSolver {
  WeekSolver(this.slots) {
    var count = 0;
    for (final slot in slots) {
      _start.add(count);
      count += slot.spots.length;
    }
    final spots = [for (final slot in slots) ...slot.spots];
    _spots = spots;
    _count = count;
    _clash = Uint8List(count * count);
    for (var a = 0; a < count; a++) {
      for (var b = a + 1; b < count; b++) {
        if (!spotsClash(spots[a], spots[b])) continue;
        _clash[a * count + b] = 1;
        _clash[b * count + a] = 1;
      }
    }
  }

  final List<WeekSlot> slots;
  final _start = <int>[];
  late final List<ClassSpot> _spots;
  late final int _count;
  late final Uint8List _clash;

  bool _clashes(int slotA, int spotA, int slotB, int spotB) =>
      _clash[(_start[slotA] + spotA) * _count + _start[slotB] + spotB] == 1;

  // locks name a slot and its spot, near is the week to leave as it is where possible
  List<Week> solve({
    WeekWay way = WeekWay.fewerDays,
    Map<int, int> locks = const {},
    Week? near,
  }) {
    if (slots.isEmpty) return const [];
    final options = _options(locks);
    final order = _order(options);
    var states = [_Partial.empty];
    for (final slot in order) {
      final next = <_Partial>[];
      for (final state in states) {
        for (final spot in options[slot]) {
          if (_fits(state.picks, slot, spot)) {
            next.add(_add(state, slot, spot, near));
          }
        }
      }
      for (final state in next) {
        state.cost = state.base + state.days.cost(way);
      }
      next.sort((a, b) => a.cost.compareTo(b.cost));
      states = next.length > _width ? next.sublist(0, _width) : next;
      if (states.isEmpty) break;
    }
    if (states.isEmpty) {
      final any = _anyWeek(options);
      return [?any];
    }
    return [
      for (final state in states.take(maxWeeks)) state.week(slots.length),
    ];
  }

  bool hasAny() => slots.isEmpty || _anyWeek(_options(const {})) != null;

  // which spots of one slot still leave a whole week
  Set<int> open(int slot, {Map<int, int> locks = const {}}) => {
    for (var spot = 0; spot < slots[slot].spots.length; spot++)
      if (_anyWeek(_options({...locks, slot: spot})) != null) spot,
  };

  List<List<int>> _options(Map<int, int> locks) => [
    for (final (index, slot) in slots.indexed)
      [
        for (var spot = 0; spot < slot.spots.length; spot++)
          if (locks[index] == null || locks[index] == spot) spot,
      ],
  ];

  List<int> _order(List<List<int>> options) =>
      [for (var slot = 0; slot < slots.length; slot++) slot]
        ..sort((a, b) => options[a].length.compareTo(options[b].length));

  bool _fits(List<(int, int)> picks, int slot, int spot) {
    for (final (other, chosen) in picks) {
      if (_clashes(slot, spot, other, chosen)) return false;
    }
    return true;
  }

  _Partial _add(_Partial state, int slot, int spot, Week? near) {
    final chosen = _spots[_start[slot] + spot];
    final isMoved = near != null && near[slot] != spot;
    return _Partial(
      picks: [...state.picks, (slot, spot)],
      days: state.days.plus(chosen),
      base:
          state.base +
          (chosen.isFull ? _fullCost : 0) +
          (isMoved && near[slot] >= 0 ? _moveCost : 0),
    );
  }

  // goes back where it is stuck, always on with the slot that has the least left
  Week? _anyWeek(List<List<int>> options) {
    final week = List.filled(slots.length, -1);
    var steps = 0;
    bool place(List<List<int>> left) {
      if (++steps > _maxSteps) return false;
      var slot = -1;
      for (var i = 0; i < week.length; i++) {
        if (week[i] >= 0) continue;
        if (left[i].isEmpty) return false;
        if (slot < 0 || left[i].length < left[slot].length) slot = i;
      }
      if (slot < 0) return true;
      for (final spot in left[slot]) {
        week[slot] = spot;
        final next = [
          for (var i = 0; i < week.length; i++)
            if (week[i] >= 0)
              left[i]
            else
              [
                for (final other in left[i])
                  if (!_clashes(slot, spot, i, other)) other,
              ],
        ];
        if (place(next)) return true;
        week[slot] = -1;
      }
      return false;
    }

    return place(options) ? week : null;
  }
}

class _Partial {
  _Partial({required this.picks, required this.days, required this.base});

  static final empty = _Partial(picks: const [], days: _Days.empty, base: 0);

  final List<(int, int)> picks;
  final _Days days;
  final double base;
  double cost = 0;

  Week week(int length) {
    final week = List.filled(length, -1);
    for (final (slot, spot) in picks) {
      week[slot] = spot;
    }
    return week;
  }
}

// when each day starts and ends and how much of it is taken
class _Days {
  const _Days(this._from, this._to, this._taken, this._hours);

  static final empty = _Days(
    List.filled(8, 24 * 60),
    List.filled(8, 0),
    List.filled(8, 0),
    0,
  );

  final List<int> _from;
  final List<int> _to;
  final List<int> _taken;

  // the starts of all classes together
  final int _hours;

  _Days plus(ClassSpot spot) {
    if (spot.meets.isEmpty) return this;
    final (from, to, taken) = ([..._from], [..._to], [..._taken]);
    var hours = _hours;
    for (final meet in spot.meets) {
      hours += meet.from;
      final day = meet.weekday;
      if (meet.from < from[day]) from[day] = meet.from;
      if (meet.to > to[day]) to[day] = meet.to;
      taken[day] += meet.to - meet.from;
    }
    return _Days(from, to, taken, hours);
  }

  double cost(WeekWay way) {
    var (days, gaps, starts) = (0, 0, 0);
    for (var day = 1; day < 8; day++) {
      if (_taken[day] == 0) continue;
      days++;
      starts += 24 * 60 - _from[day];
      // two halves of a term may share an hour
      final free = _to[day] - _from[day] - _taken[day];
      if (free > 0) gaps += free;
    }
    if (days == 0) return 0;
    return switch (way) {
      WeekWay.fewerDays => days * 1e4 + gaps,
      WeekWay.mornings => _hours + gaps / 1e4,
      WeekWay.laterStart => starts / days * 100 + gaps / 10,
      WeekWay.fewerGaps => gaps * 100.0 + days,
    };
  }
}
