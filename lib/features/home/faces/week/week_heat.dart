import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'week_face_data.dart';

// where each day of the grid sits
@immutable
class HeatLayout {
  const HeatLayout({
    required this.firstDay,
    required this.cell,
    required this.radius,
    required this.pitch,
    required this.isByColumn,
  });

  final int firstDay;
  final double cell;
  final double radius;

  // from one cell to the next, across and down
  final Offset pitch;

  // a week runs down a column, otherwise along a row
  final bool isByColumn;

  Size sizeFor(int days) {
    final weeks = (days - firstDay) ~/ 7;
    final (columns, rows) = isByColumn ? (weeks, 7) : (7, weeks);
    return Size((columns - 1) * pitch.dx + cell, (rows - 1) * pitch.dy + cell);
  }

  Rect rectOf(int day) {
    final week = (day - firstDay) ~/ 7;
    final weekday = (day - firstDay) % 7;
    final (column, row) = isByColumn ? (week, weekday) : (weekday, week);
    return Offset(column * pitch.dx, row * pitch.dy) & Size.square(cell);
  }

  int dayAt(Offset spot) {
    final column = spot.dx ~/ pitch.dx;
    final row = spot.dy ~/ pitch.dy;
    return firstDay + (isByColumn ? column * 7 + row : row * 7 + column);
  }
}

// one painter and one spring, a widget per day would be ninety of them
class WeekHeat extends StatefulWidget {
  const WeekHeat({
    super.key,
    required this.data,
    required this.layout,
    this.onTap,
  });

  final WeekFaceData data;
  final HeatLayout layout;

  // what the tile opens, a day has nothing of its own
  final VoidCallback? onTap;

  @override
  State<WeekHeat> createState() => _WeekHeatState();
}

class _WeekHeatState extends State<WeekHeat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );
  int? _pressed;

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  void _down(TapDownDetails details) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    final day = widget.layout.dayAt(details.localPosition);
    if (day > widget.data.today) return;
    setState(() => _pressed = day);
    _spring(1, NumerSpring.press);
  }

  void _release() {
    if (_pressed != null) _spring(0, NumerSpring.pop);
  }

  void _spring(double target, NumerSpring spring) =>
      _press.springTo(target, spring, velocity: _press.velocity);

  // a tap, so a hold that opens the menu of the tile or a scroll cancels it
  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTapDown: _down,
    onTapUp: (_) => _release(),
    onTapCancel: _release,
    onTap: widget.onTap,
    child: RepaintBoundary(
      child: CustomPaint(
        size: widget.layout.sizeFor(widget.data.days.length),
        painter: _HeatPainter(
          data: widget.data,
          layout: widget.layout,
          colors: Theme.of(context).colorScheme,
          pressed: _pressed,
          press: _press,
        ),
      ),
    ),
  );
}

class _HeatPainter extends CustomPainter {
  _HeatPainter({
    required this.data,
    required this.layout,
    required this.colors,
    required this.pressed,
    required this.press,
  }) : super(repaint: press);

  final WeekFaceData data;
  final HeatLayout layout;
  final ColorScheme colors;
  final int? pressed;
  final Animation<double> press;

  @override
  void paint(Canvas canvas, Size size) {
    for (var day = layout.firstDay; day <= data.today; day++) {
      final amount = day == pressed ? press.value : 0.0;
      final rect = layout.rectOf(day);
      final scale = 1 - (1 - _pressedScale) * amount;
      final shown = Rect.fromCenter(
        center: rect.center,
        width: rect.width * scale,
        height: rect.height * scale,
      );
      final shape = RRect.fromRectAndRadius(
        shown,
        Radius.circular(layout.radius),
      );
      canvas.drawRRect(shape, Paint()..color = _colorOf(data.days[day]));
      if (day == data.today) {
        canvas.drawRRect(
          shape.deflate(0.75),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = colors.onSurface,
        );
      }
    }
  }

  Color _colorOf(int seconds) => switch (seconds ~/ 60) {
    0 => colors.onSurfaceVariant.withValues(alpha: 0.12),
    < 60 => colors.primary.withValues(alpha: 0.3),
    < 135 => colors.primary.withValues(alpha: 0.6),
    _ => colors.primary,
  };

  @override
  bool shouldRepaint(_HeatPainter old) =>
      old.data != data ||
      old.layout != layout ||
      old.colors != colors ||
      old.pressed != pressed;
}

// a cell is small, so it has to shrink more than a button to be seen
const _pressedScale = 0.84;
