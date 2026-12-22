import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:numer_ui/numer_ui.dart';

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
    final stage = box;
    if (stage == null) return false;
    final transform = Matrix4.tryInvert(stage.getTransformTo(null));
    final result = BoxHitTestResult();
    final hit = result.addWithRawTransform(
      transform: transform,
      position: point,
      hitTest: (result, position) => stage.hitTest(result, position: position),
    );
    if (!hit) return false;
    final binding = GestureBinding.instance;
    result.add(HitTestEntry(binding));
    final pointer = ++_pointer;
    NumerFeedback.silently(() {
      binding.dispatchEvent(
        PointerDownEvent(pointer: pointer, position: point),
        result,
      );
      binding.dispatchEvent(
        PointerUpEvent(pointer: pointer, position: point),
        result,
      );
    });
    return true;
  }
}
