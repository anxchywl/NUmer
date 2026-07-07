import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

// keeps every touch from the page except on the lit target, which it only watches
class HomeTourTouch extends SingleChildRenderObjectWidget {
  const HomeTourTouch({
    super.key,
    required this.isOn,
    required this.open,
    required this.slop,
    required this.onDown,
    required this.onLost,
    required super.child,
  });

  final bool isOn;
  final Rect? open;
  final double slop;
  final VoidCallback onDown;
  final VoidCallback onLost;

  @override
  RenderHomeTourTouch createRenderObject(BuildContext context) =>
      RenderHomeTourTouch(this);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderHomeTourTouch renderObject,
  ) => renderObject.config = this;
}

class RenderHomeTourTouch extends RenderProxyBox {
  RenderHomeTourTouch(this.config);

  HomeTourTouch config;
  int? _pointer;
  Offset _start = Offset.zero;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!config.isOn || !size.contains(position)) return false;
    if (hitTestChildren(result, position: position)) return true;
    result.add(BoxHitTestEntry(this, position));
    return !(config.open?.contains(position) ?? false);
  }

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (event is PointerDownEvent) {
      if (_pointer != null || config.open?.contains(event.position) != true) {
        return;
      }
      _pointer = event.pointer;
      _start = event.position;
      config.onDown();
      return;
    }
    if (event.pointer != _pointer) return;
    final isOver = event is PointerUpEvent || event is PointerCancelEvent;
    final slid = (event.position - _start).distance > config.slop;
    if (!isOver && !slid) return;
    _pointer = null;
    config.onLost();
  }
}
