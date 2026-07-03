import 'package:flutter/widgets.dart';

import 'grid/home_grid_controller.dart';

// where the parts of home are on the screen, for a tour that points at them
class HomeAnchors {
  HomeAnchors(this.controller);

  // its events say when a tile was lifted and dropped
  final HomeGridController controller;
  final GlobalKey streak = GlobalKey();
  final GlobalKey plus = GlobalKey();

  Rect? get streakRect => _rectOf(streak);
  Rect? get plusRect => _rectOf(plus);
  Rect? tileRect(int id) => controller.screenRectOf(id);

  Rect? _rectOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}
