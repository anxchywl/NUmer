import 'dart:async';

import 'package:flutter/gestures.dart';

import 'home_tile_drag.dart';

const _hold = Duration(milliseconds: 500);
const _pressAfter = Duration(milliseconds: 180);

// takes a finger from the page scroll and the tab swipe: at once while editing, else after a hold
class HomeTileRecognizer extends OneSequenceGestureRecognizer {
  HomeTileRecognizer({super.debugOwner})
    : super(allowedButtonsFilter: (buttons) => buttons == kPrimaryButton);

  Duration holdTime = _hold;
  bool isEditing = false;
  void Function(PointerDownEvent)? onGrab;
  void Function(PointerDownEvent)? onHold;
  void Function(bool)? onPressing;

  PointerDownEvent? _down;
  Timer? _holdTimer;
  Timer? _pressTimer;
  bool _isPressing = false;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    if (_down != null) return;
    super.addAllowedPointer(event);
    if (isEditing) {
      resolve(GestureDisposition.accepted);
      stopTrackingPointer(event.pointer);
      onGrab?.call(event);
      return;
    }
    _down = event;
    _pressTimer = Timer(_pressAfter, () => _press(true));
    _holdTimer = Timer(holdTime, () {
      _clear();
      resolve(GestureDisposition.accepted);
      stopTrackingPointer(event.pointer);
      onHold?.call(event);
    });
  }

  void _press(bool down) {
    if (down == _isPressing) return;
    _isPressing = down;
    onPressing?.call(down);
  }

  void _clear() {
    _down = null;
    _holdTimer?.cancel();
    _pressTimer?.cancel();
    _press(false);
  }

  @override
  void handleEvent(PointerEvent event) {
    final down = _down;
    if (down == null || event.pointer != down.pointer) return;
    final moved = (event.position - down.position).distance > homeDragSlop;
    final ended = event is PointerUpEvent || event is PointerCancelEvent;
    if (!moved && !ended) return;
    _clear();
    resolve(GestureDisposition.rejected);
    stopTrackingPointer(event.pointer);
  }

  @override
  void rejectGesture(int pointer) {
    if (_down?.pointer == pointer) _clear();
    super.rejectGesture(pointer);
    stopTrackingPointer(pointer);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {}

  @override
  void dispose() {
    onPressing = null;
    _clear();
    super.dispose();
  }

  @override
  String get debugDescription => 'home tile';
}
