import 'package:flutter/widgets.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/navigation/tab_order.dart';

const _barPadding = NumerSpace.sm;
const _gap = NumerSpace.lg;
const _bucketHeight = 88.0;

// which tabs are in the bar and which in the bucket under it, and where each one stands
class TabBoardPlaces {
  const TabBoardPlaces(this.shown, this.hidden, this.width);

  static const height = NumerTabBar.height + _gap + _bucketHeight;

  final List<String> shown;
  final List<String> hidden;
  final double width;

  Rect get bar => Rect.fromLTWH(0, 0, width, NumerTabBar.height);
  Rect get bucket =>
      Rect.fromLTWH(0, NumerTabBar.height + _gap, width, _bucketHeight);

  Rect of(String id) {
    final at = shown.indexOf(id);
    if (at >= 0) {
      final slot = (width - 2 * _barPadding) / shown.length;
      return Rect.fromLTWH(_barPadding + at * slot, 0, slot, bar.height);
    }
    final slot = _bucketSlot(hidden.length);
    return Rect.fromLTWH(
      (width - slot * hidden.length) / 2 + hidden.indexOf(id) * slot,
      bucket.center.dy - NumerTabBar.height / 2,
      slot,
      NumerTabBar.height,
    );
  }

  // the held tab makes room where it would land, a place that is not free changes nothing
  TabBoardPlaces holding(String id, Offset center) {
    final inBar = [...shown]..remove(id);
    final inBucket = [...hidden]..remove(id);
    if (center.dy < bar.bottom + _gap / 2) {
      if (inBar.length >= TabOrder.max) return this;
      final slot = (width - 2 * _barPadding) / (inBar.length + 1);
      _insert(inBar, id, (center.dx - _barPadding) / slot);
    } else {
      if (inBar.length < TabOrder.min) return this;
      final count = inBucket.length + 1;
      final slot = _bucketSlot(count);
      _insert(inBucket, id, (center.dx - (width - slot * count) / 2) / slot);
    }
    return TabBoardPlaces(inBar, inBucket, width);
  }

  // where a step without a drag leads, null when it leads nowhere
  TabBoardPlaces? moved(String id, int by) {
    final to = shown.indexOf(id) + by;
    if (!shown.contains(id) || to < 0 || to >= shown.length) return null;
    final next = [...shown]..remove(id);
    return TabBoardPlaces(next..insert(to, id), hidden, width);
  }

  TabBoardPlaces? switched(String id) {
    if (shown.contains(id)) {
      if (shown.length <= TabOrder.min) return null;
      return TabBoardPlaces([...shown]..remove(id), [...hidden, id], width);
    }
    if (shown.length >= TabOrder.max) return null;
    return TabBoardPlaces([...shown, id], [...hidden]..remove(id), width);
  }

  double _bucketSlot(int count) =>
      width / (count > TabOrder.max ? count : TabOrder.max);

  static void _insert(List<String> ids, String id, double at) =>
      ids.insert(at.floor().clamp(0, ids.length), id);
}
