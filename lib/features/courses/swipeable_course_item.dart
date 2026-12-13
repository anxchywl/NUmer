import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const _binSize = 48.0;

// how far a row is dragged before it asks, as a share of its width
const _askAt = 0.5;

class SwipeableCourseItem extends StatefulWidget {
  const SwipeableCourseItem({
    super.key,
    required this.child,
    required this.confirmDelete,
    required this.onDelete,
    this.isLocked = false,
  });

  final Widget child;
  final Future<bool> Function() confirmDelete;
  final VoidCallback onDelete;

  // stays where it is
  final bool isLocked;

  @override
  State<SwipeableCourseItem> createState() => _SwipeableCourseItemState();
}

class _SwipeableCourseItemState extends State<SwipeableCourseItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _offset = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );
  bool _isAsking = false;
  double _width = 0;

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  void _update(DragUpdateDetails details) {
    if (_isAsking || widget.isLocked) return;
    final limit = _width * _askAt;
    _offset.value = (_offset.value + details.primaryDelta!).clamp(
      -limit,
      limit,
    );
    if (_offset.value.abs() >= limit) _ask();
  }

  void _end([DragEndDetails? details]) {
    if (!_isAsking) _settle();
  }

  Future<void> _ask() async {
    _isAsking = true;
    NumerFeedback.play(NumerTouch.lift);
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
