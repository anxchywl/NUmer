import 'package:flutter/widgets.dart';
import 'package:numer_app/features/home/home.dart';
import 'package:provider/provider.dart';

import 'sample_providers.dart';

// what the tour changes on home lasts until it leaves that page
class TourHome extends StatelessWidget {
  const TourHome({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider<HomeLayoutStore>(
    create: (_) => _TourLayout(TourPreferences()),
    child: child,
  );
}

class _TourLayout extends HomeLayoutStore {
  _TourLayout(super.prefs);

  @override
  List<HomePlacement> tiles(String uid) => _shown;

  @override
  Future<void> reorder(String uid, List<int> ids) async =>
      _show([for (final id in ids) _shown.firstWhere((tile) => tile.id == id)]);

  @override
  Future<void> resize(String uid, int id, HomeWidgetSize size) async => _show([
    for (final tile in _shown) tile.id == id ? tile.resized(size) : tile,
  ]);

  @override
  Future<void> remove(String uid, int id) async => _show([
    for (final tile in _shown)
      if (tile.id != id) tile,
  ]);

  @override
  HomePlacement add(
    String uid,
    HomeWidgetKind kind,
    HomeWidgetSize size, {
    int? at,
  }) {
    final added = HomePlacement(
      id: _shown.fold(0, (top, tile) => tile.id > top ? tile.id : top) + 1,
      kind: kind,
      size: size,
    );
    _show([..._shown]..insert(at ?? _shown.length, added));
    return added;
  }

  void _show(List<HomePlacement> tiles) {
    _shown = tiles;
    notifyListeners();
  }

  List<HomePlacement> _shown = const [
    HomePlacement(
      id: 1,
      kind: HomeWidgetKind.today,
      size: HomeWidgetSize.small,
    ),
    HomePlacement(
      id: 2,
      kind: HomeWidgetKind.habits,
      size: HomeWidgetSize.small,
    ),
    HomePlacement(
      id: 3,
      kind: HomeWidgetKind.upcoming,
      size: HomeWidgetSize.medium,
    ),
    HomePlacement(
      id: 4,
      kind: HomeWidgetKind.week,
      size: HomeWidgetSize.medium,
    ),
  ];
}
