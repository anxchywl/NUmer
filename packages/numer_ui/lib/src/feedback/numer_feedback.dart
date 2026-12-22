import 'dart:async';

import 'package:flutter/services.dart';

const _oneAnswer = Duration(milliseconds: 400);

// what a finger did, a later one is stronger
enum NumerTouch {
  // pressed a word or a row
  tap(HapticFeedback.lightImpact),
  icon(HapticFeedback.lightImpact),
  // a filled button
  button(HapticFeedback.lightImpact),
  // a tile, a panel or a row with a face of its own
  card(HapticFeedback.lightImpact),
  tab(HapticFeedback.lightImpact),
  nudge(HapticFeedback.lightImpact),
  // a pop-up left or came
  close(HapticFeedback.selectionClick),
  open(HapticFeedback.lightImpact),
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

  static final _silent = Object();

  static T silently<T>(T Function() action) =>
      runZoned(action, zoneValues: {_silent: true});

  static NumerTouch? _next;
  static final _sinceLast = Stopwatch();

  static void vibrate(NumerTouch touch) => unawaited(touch.vibrate());

  // a press and what it leads to at once are one touch, the strongest of them
  static void play(NumerTouch touch) {
    if (Zone.current[_silent] == true) return;
    final next = _next;
    if (next == null) scheduleMicrotask(_flush);
    if (next == null || touch.index > next.index) _next = touch;
  }

  // a pop-up that a press sent away was already answered by that press
  static void playClose() {
    if (_sinceLast.isRunning && _sinceLast.elapsed < _oneAnswer) return;
    play(NumerTouch.close);
  }

  static void _flush() {
    final touch = _next;
    _next = null;
    if (touch == null) return;
    _sinceLast
      ..reset()
      ..start();
    player(touch);
  }
}
