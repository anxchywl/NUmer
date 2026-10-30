import 'dart:async';

import 'package:flutter/services.dart';

// what a finger did, a later one is stronger
enum NumerTouch {
  // pressed a button or a row
  tap(HapticFeedback.lightImpact),
  // went on to another value or place
  pick(HapticFeedback.selectionClick),
  on(HapticFeedback.lightImpact),
  off(HapticFeedback.lightImpact),
  // held something until it came off
  lift(HapticFeedback.mediumImpact),
  drop(HapticFeedback.lightImpact),
  remove(HapticFeedback.mediumImpact),
  // finished what was worked for
  done(HapticFeedback.mediumImpact);

  const NumerTouch(this.vibrate);

  final Future<void> Function() vibrate;
}

abstract final class NumerFeedback {
  // the host puts its own here to add sounds and ask its settings
  static void Function(NumerTouch touch) player = vibrate;

  static NumerTouch? _next;

  static void vibrate(NumerTouch touch) => unawaited(touch.vibrate());

  // a press and what it leads to at once are one touch, the strongest of them
  static void play(NumerTouch touch) {
    final next = _next;
    if (next == null) scheduleMicrotask(_flush);
    if (next == null || touch.index > next.index) _next = touch;
  }

  static void _flush() {
    final touch = _next;
    _next = null;
    if (touch != null) player(touch);
  }
}
