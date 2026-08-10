import 'dart:async';

import 'package:flutter/gestures.dart';

const _hold = Duration(milliseconds: 500);

// a finger needs a short rest to lift a row, so the edited list still scrolls
const _rest = Duration(milliseconds: 180);

// takes the finger from the page and the tabs once it has rested on a row
class HabitRowRecognizer extends OneSequenceGestureRecognizer {
  HabitRowRecognizer({super.debugOwner})
    : super(allowedButtonsFilter: (buttons) => buttons == kPrimaryButton);

  bool isEditing = false;
  void Function(Offset at)? onHeld;
  void Function(Offset at)? onMove;
  void Function(double velocity)? onEnd;
  void Function()? onCancel;

  PointerDownEvent? _down;
  Timer? _timer;
  bool _isHeld = false;
  VelocityTracker? _velocity;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    if (_down != null) return;
    super.addAllowedPointer(event);
    _down = event;
    _velocity = VelocityTracker.withKind(event.kind);
    _timer = Timer(isEditing ? _rest : _hold, () {
      _isHeld = true;
      resolve(GestureDisposition.accepted);
      onHeld?.call(event.position);
    });
  }

  @override
  void handleEvent(PointerEvent event) {
    final down = _down;
    if (down == null || event.pointer != down.pointer) return;
    if (_isHeld) return _follow(event);
    final hasMoved = (event.position - down.position).distance > kTouchSlop / 2;
    if (hasMoved || event is PointerUpEvent || event is PointerCancelEvent) {
      _forget();
      resolve(GestureDisposition.rejected);
      stopTrackingPointer(event.pointer);
    }
  }

  void _follow(PointerEvent event) {
    if (event is PointerMoveEvent) {
      _velocity?.addPosition(event.timeStamp, event.position);
      onMove?.call(event.position);
      return;
    }
    if (event is! PointerUpEvent && event is! PointerCancelEvent) return;
    final speed = _velocity?.getVelocity().pixelsPerSecond.dy ?? 0;
    _forget();
    stopTrackingPointer(event.pointer);
    event is PointerUpEvent ? onEnd?.call(speed) : onCancel?.call();
  }

  void _forget() {
    _timer?.cancel();
    _down = null;
    _isHeld = false;
  }

  @override
  void rejectGesture(int pointer) {
    if (_down?.pointer == pointer && !_isHeld) _forget();
    super.rejectGesture(pointer);
    stopTrackingPointer(pointer);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {}

  @override
  void dispose() {
    final wasHeld = _isHeld;
    _forget();
    if (wasHeld) onCancel?.call();
    super.dispose();
  }

  @override
  String get debugDescription => 'habit row';
}
