import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'liquid_mark.dart';

// as wide as the icon on the sign-in page
const _size = 84.0;
const _scale = 60.0;
const _round = Duration(milliseconds: 2600);

// the dot leaves the letter and sinks back into it between these moments of the launch
const _sunk = 0.5;
const _free = 0.71;

// far above the letter, so no water is drawn
const _noWater = -4000.0;

// full-screen wait, quiet while the launch picture covers it
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key, required this.message, this.quiet = false});

  final String message;
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return Semantics(
      container: true,
      label: message,
      child: quiet
          ? ColoredBox(color: surface, child: const SizedBox.expand())
          : Scaffold(
              backgroundColor: surface,
              body: const Center(child: _WaitingMark()),
            ),
    );
  }
}

class _WaitingMark extends StatefulWidget {
  const _WaitingMark();

  @override
  State<_WaitingMark> createState() => _WaitingMarkState();
}

class _WaitingMarkState extends State<_WaitingMark>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(vsync: this, duration: _round);
  final _mark = LiquidMark();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.value = 0;
    } else if (!_turn.isAnimating) {
      unawaited(_turn.repeat());
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: const Size.square(_size),
      painter: _MarkPainter(
        _turn,
        _mark,
        Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.turn, this.mark, this.color) : super(repaint: turn);

  final Animation<double> turn;
  final LiquidMark mark;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final sink = (1 - math.cos(turn.value * 2 * math.pi)) / 2;
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(_scale);
    mark.drawRising(
      canvas,
      Paint()..color = color,
      _free + (_sunk - _free) * sink,
      _noWater,
      0,
      0,
    );
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color;
}
