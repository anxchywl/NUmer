import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:numer_ui/numer_ui.dart';

const _hold = Duration(milliseconds: 560);
const _travel = Duration(milliseconds: 950);
// long enough for the others to make room
const _rest = Duration(milliseconds: 420);

class StageInput {
  StageInput(this.surface);

  final GlobalKey surface;
  static int _pointer = 1000000;

  RenderBox? get box {
    final render = surface.currentContext?.findRenderObject();
    return render is RenderBox && render.attached && render.hasSize
        ? render
        : null;
  }

  Rect? boundsOf(BuildContext? context) {
    if (context == null || !context.mounted) return null;
    final render = context.findRenderObject();
    if (render is! RenderBox ||
        !render.attached ||
        !render.hasSize ||
        render.size.isEmpty) {
      return null;
    }
    return MatrixUtils.transformRect(
      render.getTransformTo(null),
      Offset.zero & render.size,
    );
  }

  Iterable<BuildContext> find(bool Function(Widget) matches) {
    final root = surface.currentContext;
    if (root == null) return const [];
    final found = <BuildContext>[];
    void visit(Element element) {
      if (element.widget is Offstage && (element.widget as Offstage).offstage) {
        return;
      }
      if (matches(element.widget)) found.add(element);
      element.visitChildren(visit);
    }

    root.visitChildElements(visit);
    return found;
  }

  bool tap(Offset point) {
    final hit = _hitAt(point);
    if (hit == null) return false;
    final pointer = ++_pointer;
    _send(PointerDownEvent(pointer: pointer, position: point), hit);
    _send(PointerUpEvent(pointer: pointer, position: point), hit);
    return true;
  }

  // holds what lies at one place, takes it to another and lets go
  Future<void> carry(Offset from, Offset to) async {
    final hit = _hitAt(from);
    if (hit == null) return;
    final pointer = ++_pointer;
    var at = from;
    _send(PointerDownEvent(pointer: pointer, position: from), hit);
    await _during(_hold, (_) {});
    await _during(_travel, (part) {
      final next = Offset.lerp(
        from,
        to,
        Curves.easeInOutCubic.transform(part),
      )!;
      _send(
        PointerMoveEvent(
          pointer: pointer,
          position: next,
          delta: next - at,
          timeStamp: SchedulerBinding.instance.currentSystemFrameTimeStamp,
        ),
        hit,
      );
      at = next;
    });
    await _during(_rest, (_) {});
    _send(
      box == null
          ? PointerCancelEvent(pointer: pointer, position: at)
          : PointerUpEvent(pointer: pointer, position: at),
      hit,
    );
  }

  Future<void> _during(Duration time, void Function(double part) step) async {
    final frames = SchedulerBinding.instance;
    await frames.endOfFrame;
    final start = frames.currentSystemFrameTimeStamp;
    var part = 0.0;
    while (part < 1 && box != null) {
      await frames.endOfFrame;
      final passed = frames.currentSystemFrameTimeStamp - start;
      part = (passed.inMicroseconds / time.inMicroseconds).clamp(0.0, 1.0);
      step(part);
    }
  }

  void _send(PointerEvent event, HitTestResult hit) => NumerFeedback.silently(
    () => GestureBinding.instance.dispatchEvent(event, hit),
  );

  HitTestResult? _hitAt(Offset point) {
    final stage = box;
    if (stage == null) return null;
    final transform = Matrix4.tryInvert(stage.getTransformTo(null));
    final result = BoxHitTestResult();
    final hit = result.addWithRawTransform(
      transform: transform,
      position: point,
      hitTest: (result, position) => stage.hitTest(result, position: position),
    );
    if (!hit) return null;
    return result..add(HitTestEntry(GestureBinding.instance));
  }
}
