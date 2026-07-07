import 'dart:math';

import 'package:flutter/widgets.dart';

const _revealTop = 12.0;
const _revealBottom = 16.0;
const _reveal = Duration(milliseconds: 400);

// translates between the screen and the grid units the tiles are laid out in
class HomeGridViewport {
  final ScrollController scroll = ScrollController();
  final GlobalKey originKey = GlobalKey();

  double scale = 1;
  // the header shrinks with the scroll, so its edge depends on the offset
  double Function(double offset) topEdgeAt = (_) => 0;
  double bottomEdge = double.infinity;

  double get offset => scroll.hasClients ? scroll.offset : 0;
  double get topEdge => topEdgeAt(offset);

  Offset? get origin {
    final box = originKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero);
  }

  Rect? toScreen(Rect rect) {
    final at = origin;
    if (at == null) return null;
    return (at + rect.topLeft * scale) & (rect.size * scale);
  }

  Offset toGrid(Offset screen) => (screen - (origin ?? Offset.zero)) / scale;

  // how far the page really moved, in grid units
  bool scrollBy(double delta) {
    if (!scroll.hasClients) return false;
    final position = scroll.position;
    final next = (position.pixels + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (next == position.pixels) return false;
    position.jumpTo(next);
    return true;
  }

  void reveal(Rect rect, {required bool reduced}) {
    final shown = toScreen(rect);
    if (shown == null || !scroll.hasClients) return;
    var target = offset + max(0.0, shown.bottom + _revealBottom - bottomEdge);
    final top = shown.top + offset - target;
    final edge = topEdgeAt(target) + _revealTop;
    if (top < edge) target -= edge - top;
    _scrollTo(target, reduced: reduced);
  }

  void toTop({required bool reduced}) {
    if (scroll.hasClients) _scrollTo(0, reduced: reduced);
  }

  void _scrollTo(double wanted, {required bool reduced}) {
    final position = scroll.position;
    final target = wanted.clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - offset).abs() < 1) return;
    if (reduced) {
      position.jumpTo(target);
      return;
    }
    position.animateTo(target, duration: _reveal, curve: Curves.easeOutCubic);
  }

  void dispose() => scroll.dispose();
}
