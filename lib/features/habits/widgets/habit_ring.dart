import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/shared/widgets/spring_value.dart';

import 'habit_colors.dart';

const _finish = Duration(milliseconds: 620);
const _undo = Duration(milliseconds: 100);
const _disc = Interval(0.35, 0.8, curve: Curves.easeOutBack);
const _check = Interval(0.6, 1, curve: Curves.easeOut);

// fills with the day's progress, then closes into a disc with a check
class HabitRing extends StatefulWidget {
  const HabitRing({
    super.key,
    required this.color,
    required this.share,
    required this.isDone,
    this.size = 36,
    this.stroke = 4,
    this.hasTrack = true,
    this.isHeld = false,
  });

  final Color color;
  final double share;
  final bool isDone;
  final double size;
  final double stroke;
  final bool hasTrack;

  // under a finger the arc follows it instead of springing
  final bool isHeld;

  @override
  State<HabitRing> createState() => _HabitRingState();
}

class _HabitRingState extends State<HabitRing>
    with SingleTickerProviderStateMixin {
  late final _done = AnimationController(
    vsync: this,
    duration: _finish,
    reverseDuration: _undo,
    value: widget.isDone ? 1 : 0,
  );

  @override
  void didUpdateWidget(HabitRing old) {
    super.didUpdateWidget(old);
    if (old.isDone == widget.isDone) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _done.value = widget.isDone ? 1 : 0;
    } else {
      widget.isDone ? _done.forward() : _done.reverse();
    }
  }

  @override
  void dispose() {
    _done.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final share = widget.isDone ? 1.0 : widget.share;
    return SizedBox.square(
      dimension: widget.size,
      child: widget.isHeld
          ? _paint(context, share)
          : SpringValue(
              value: share,
              spring: NumerSpring.reflow,
              builder: _paint,
            ),
    );
  }

  Widget _paint(BuildContext context, double share) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _RingPainter(
        done: _done,
        share: share.clamp(0.0, 1.0),
        color: widget.color,
        track: widget.hasTrack ? scheme.outline.withValues(alpha: 0.4) : null,
        mark: habitMark(scheme, widget.color),
        stroke: widget.stroke,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.done,
    required this.share,
    required this.color,
    required this.track,
    required this.mark,
    required this.stroke,
  }) : super(repaint: done);

  final Animation<double> done;
  final double share;
  final Color color;
  final Color? track;
  final Color mark;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final radius = (size.width - stroke) / 2;
    if (track case final track?) {
      line
        ..color = track
        ..strokeWidth = stroke / 2;
      canvas.drawCircle(center, radius, line);
    }
    if (share > 0.004) {
      line
        ..color = color
        ..strokeWidth = stroke;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * share,
        false,
        line,
      );
    }
    final disc = _disc.transform(done.value);
    if (disc > 0) {
      canvas.drawCircle(
        center,
        size.width / 2 * lerpDouble(0.4, 1, disc)!,
        Paint()..color = color.withValues(alpha: disc.clamp(0.0, 1.0)),
      );
    }
    _drawCheck(canvas, size, line);
  }

  void _drawCheck(Canvas canvas, Size size, Paint line) {
    final drawn = _check.transform(done.value);
    if (drawn <= 0) return;
    final unit = size.width / 36;
    final path = Path()
      ..moveTo(11.5 * unit, 18.6 * unit)
      ..lineTo(15.9 * unit, 23 * unit)
      ..lineTo(24.7 * unit, 14 * unit);
    final whole = path.computeMetrics().single;
    canvas.drawPath(
      whole.extractPath(0, whole.length * drawn),
      line
        ..color = mark
        ..strokeWidth = 2.6 * unit
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.share != share ||
      old.color != color ||
      old.track != track ||
      old.mark != mark ||
      old.stroke != stroke;
}
