import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/tab_swipe_lock.dart';

const _binSize = 48.0;

// how far a row is dragged before it asks, as a share of its width
const _askAt = 0.5;

class SwipeableCourseItem extends StatefulWidget {
  const SwipeableCourseItem({
    super.key,
    required this.child,
    required this.confirmDelete,
    required this.onDelete,
  });

  final Widget child;
  final Future<bool> Function() confirmDelete;
  final VoidCallback onDelete;

  @override
  State<SwipeableCourseItem> createState() => _SwipeableCourseItemState();
}

class _SwipeableCourseItemState extends State<SwipeableCourseItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _offset = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );
  TabSwipeLock? _lock;
  bool _isAsking = false;
  double _width = 0;

  @override
  void initState() {
    super.initState();
    _lock = TabSwipeLock.maybeOf(context);
  }

  @override
  void dispose() {
    _lock?.release(this);
    _offset.dispose();
    super.dispose();
  }

  void _start(DragStartDetails details) => _lock?.hold(this);

  void _update(DragUpdateDetails details) {
    if (_isAsking) return;
    final limit = _width * _askAt;
    _offset.value = (_offset.value + details.primaryDelta!).clamp(
      -limit,
      limit,
    );
    if (_offset.value.abs() >= limit) _ask();
  }

  void _end([DragEndDetails? details]) {
    _lock?.release(this);
    if (!_isAsking) _settle();
  }

  Future<void> _ask() async {
    _isAsking = true;
    HapticFeedback.mediumImpact();
    final isConfirmed = await widget.confirmDelete();
    if (!mounted) return;
    // a deleted row stays aside until the list drops it
    if (isConfirmed) return widget.onDelete();
    _isAsking = false;
    _settle();
  }

  void _settle() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _offset.value = 0;
    } else {
      _offset.springTo(0, NumerSpring.release, velocity: _offset.velocity);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _width = constraints.maxWidth;
      return GestureDetector(
        onHorizontalDragStart: _start,
        onHorizontalDragUpdate: _update,
        onHorizontalDragEnd: _end,
        onHorizontalDragCancel: _end,
        child: AnimatedBuilder(
          animation: _offset,
          builder: (context, child) => Stack(
            children: [
              if (_offset.value != 0) _bin(context),
              Transform.translate(
                offset: Offset(_offset.value, 0),
                child: child,
              ),
            ],
          ),
          child: widget.child,
        ),
      );
    },
  );

  // follows at half the speed, in the middle of what the row uncovers
  Widget _bin(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    final shown = (_offset.value.abs() / (_width * _askAt * 0.2)).clamp(
      0.0,
      1.0,
    );
    final aside = _offset.value.abs() / 2 - _binSize / 2;
    return Positioned(
      left: _offset.value > 0 ? aside : null,
      right: _offset.value < 0 ? aside : null,
      top: 0,
      bottom: 0,
      child: Center(
        child: Container(
          width: _binSize,
          height: _binSize,
          decoration: BoxDecoration(
            color: error.withValues(alpha: 0.12 * shown),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.delete_outline,
            color: error.withValues(alpha: shown),
          ),
        ),
      ),
    );
  }
}
