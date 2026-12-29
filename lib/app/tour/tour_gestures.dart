import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

class TourGestures extends StatefulWidget {
  const TourGestures({
    super.key,
    required this.onTap,
    required this.onSwipe,
    required this.child,
  });

  final ValueChanged<Offset> onTap;

  // 1 goes on, -1 goes back
  final ValueChanged<int> onSwipe;
  final Widget child;

  @override
  State<TourGestures> createState() => _TourGesturesState();
}

class _TourGesturesState extends State<TourGestures> {
  double _swipe = 0;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTapUp: (details) => widget.onTap(details.globalPosition),
    dragStartBehavior: DragStartBehavior.down,
    onHorizontalDragStart: (_) => _swipe = 0,
    onHorizontalDragUpdate: (details) => _swipe += details.delta.dx,
    onHorizontalDragEnd: (_) {
      if (_swipe.abs() >= 42) widget.onSwipe(_swipe < 0 ? 1 : -1);
    },
    child: widget.child,
  );
}
