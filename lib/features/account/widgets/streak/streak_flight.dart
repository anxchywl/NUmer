import 'dart:async';

import 'package:flutter/widgets.dart';

// an avatar the stars may land on
abstract interface class StreakTarget {
  // none while its page is not in front
  RenderBox? get box;
}

// the opening of the day tells the avatars when the stars reach them
class StreakFlight extends ChangeNotifier {
  // the stars go on from here once they are at the avatar
  final seconds = ValueNotifier<double>(0);
  final _targets = <StreakTarget>{};
  Completer<void>? _landing;

  bool get isPlaying => _landing != null;

  Future<void> get landed => _landing?.future ?? Future.value();

  void addTarget(StreakTarget target) => _targets.add(target);

  void removeTarget(StreakTarget target) => _targets.remove(target);

  // the avatar on the page in front, in the coordinates of the screen
  Rect? get target {
    for (final target in _targets) {
      final box = target.box;
      if (box == null || !box.attached || !box.hasSize) continue;
      return MatrixUtils.transformRect(
        box.getTransformTo(null),
        Offset.zero & box.size,
      );
    }
    return null;
  }

  void start() {
    if (isPlaying) return;
    _landing = Completer<void>();
    notifyListeners();
  }

  void land() {
    final landing = _landing;
    if (landing == null) return;
    _landing = null;
    notifyListeners();
    landing.complete();
  }

  @override
  void dispose() {
    _landing?.complete();
    seconds.dispose();
    super.dispose();
  }
}

class StreakFlightScope extends InheritedNotifier<StreakFlight> {
  const StreakFlightScope({
    super.key,
    required StreakFlight flight,
    required super.child,
  }) : super(notifier: flight);

  static StreakFlight? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StreakFlightScope>()?.notifier;
}
