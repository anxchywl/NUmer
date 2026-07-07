import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_widget.dart';

const _defaults = [
  (HomeWidgetKind.today, HomeWidgetSize.small),
  (HomeWidgetKind.habits, HomeWidgetSize.small),
  (HomeWidgetKind.upcoming, HomeWidgetSize.medium),
  (HomeWidgetKind.week, HomeWidgetSize.medium),
];

// which tiles each account keeps on home, on this device only
class HomeLayoutStore extends ChangeNotifier {
  HomeLayoutStore(this._prefs);

  final SharedPreferences _prefs;
  String? _uid;
  List<HomePlacement> _tiles = const [];

  String _tilesKey(String uid) => 'home_layout_v1_$uid';
  String _tourKey(String uid) => 'home_tour_done_v1_$uid';
  String _tourDueKey(String uid) => 'home_tour_due_v1_$uid';

  List<HomePlacement> tiles(String uid) {
    if (_uid != uid) {
      _uid = uid;
      _tiles = _read(uid);
    }
    return List.unmodifiable(_tiles);
  }

  bool isTourDone(String uid) => _prefs.getBool(_tourKey(uid)) ?? false;

  // only a first run plans it, so an account that just updated never sees it
  bool isTourDue(String uid) =>
      !isTourDone(uid) && (_prefs.getBool(_tourDueKey(uid)) ?? false);

  Future<void> planTour(String uid) => _prefs.setBool(_tourDueKey(uid), true);

  Future<void> finishTour(String uid) async {
    await _prefs.setBool(_tourKey(uid), true);
    await _prefs.remove(_tourDueKey(uid));
  }

  Future<void> reorder(String uid, List<int> ids) {
    final byId = {for (final tile in tiles(uid)) tile.id: tile};
    if (ids.length != byId.length || !ids.toSet().containsAll(byId.keys)) {
      return Future.value();
    }
    return _save(uid, [for (final id in ids) byId[id]!]);
  }

  Future<void> resize(String uid, int id, HomeWidgetSize size) => _save(uid, [
    for (final tile in tiles(uid)) tile.id == id ? tile.resized(size) : tile,
  ]);

  Future<void> remove(String uid, int id) => _save(uid, [
    for (final tile in tiles(uid))
      if (tile.id != id) tile,
  ]);

  // returns the new tile so the caller can animate it in
  HomePlacement add(
    String uid,
    HomeWidgetKind kind,
    HomeWidgetSize size, {
    int? at,
  }) {
    final next = [...tiles(uid)];
    final id = next.fold(0, (top, tile) => tile.id > top ? tile.id : top) + 1;
    final added = HomePlacement(id: id, kind: kind, size: size);
    next.insert((at ?? next.length).clamp(0, next.length), added);
    _save(uid, next);
    return added;
  }

  Future<void> _save(String uid, List<HomePlacement> next) {
    _uid = uid;
    _tiles = next;
    notifyListeners();
    return _prefs.setString(
      _tilesKey(uid),
      jsonEncode([
        for (final tile in next)
          {'id': tile.id, 'kind': tile.kind.name, 'size': tile.size.name},
      ]),
    );
  }

  List<HomePlacement> _read(String uid) {
    final stored = _prefs.getString(_tilesKey(uid));
    if (stored == null) return _defaultTiles();
    try {
      final tiles = [
        for (final entry in jsonDecode(stored) as List)
          ?_parse(entry as Map<String, dynamic>),
      ];
      return _withOwnIds(tiles);
    } on FormatException {
      return _defaultTiles();
    } on TypeError {
      return _defaultTiles();
    }
  }

  // two tiles with one id cannot stand on the same page
  List<HomePlacement> _withOwnIds(List<HomePlacement> tiles) {
    final seen = <int>{};
    var top = tiles.fold(0, (top, tile) => max(top, tile.id));
    return [
      for (final tile in tiles)
        seen.add(tile.id)
            ? tile
            : HomePlacement(id: ++top, kind: tile.kind, size: tile.size),
    ];
  }

  // a kind this version does not know is left out
  HomePlacement? _parse(Map<String, dynamic> entry) {
    final kind = HomeWidgetKind.values.asNameMap()[entry['kind']];
    final size = HomeWidgetSize.values.asNameMap()[entry['size']];
    if (kind == null || size == null) return null;
    return HomePlacement(id: entry['id'] as int, kind: kind, size: size);
  }

  List<HomePlacement> _defaultTiles() => [
    for (final (i, (kind, size)) in _defaults.indexed)
      HomePlacement(id: i + 1, kind: kind, size: size),
  ];
}
