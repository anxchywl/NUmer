import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:numer_app/app/launch/launch_controller.dart';
import 'package:numer_app/app/launch/launch_painter.dart';
import 'package:numer_app/app/launch/launch_scope.dart';
import 'package:numer_app/app/launch/launch_timeline.dart';
import 'package:numer_app/shared/launch/entrance.dart';

// lays the launch picture over both loaders and the first page after them
class LaunchHost extends StatefulWidget {
  const LaunchHost({
    super.key,
    required this.splash,
    this.mark,
    required this.scheme,
    this.accent,
    this.onAccent,
    this.onReady,
    this.expectedWait = homeAt,
    required this.child,
  });

  final Color splash;
  final Color? mark;
  final Color? accent;
  final ColorScheme scheme;
  final ValueChanged<Color>? onAccent;
  final ValueChanged<double>? onReady;
  final double expectedWait;
  final Widget child;

  @override
  State<LaunchHost> createState() => _LaunchHostState();
}

class _LaunchHostState extends State<LaunchHost>
    with SingleTickerProviderStateMixin {
  late final LaunchController _controller;
  late final Ticker _ticker;
  LaunchPainter? _painter;
  Duration _last = Duration.zero;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _controller = LaunchController(
      reduceMotion: MediaQuery.maybeDisableAnimationsOf(context) ?? false,
      scheme: widget.scheme,
      onAccent: widget.onAccent,
      onReady: widget.onReady,
      expectedWait: widget.expectedWait,
    )..stage.addListener(_handleStage);
    _begin(widget.splash, widget.mark);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _begin(Color splash, [Color? mark]) {
    final accent = widget.accent ?? widget.scheme.primary;
    _painter = LaunchPainter(
      controller: _controller,
      splash: splash,
      accent: accent,
      mark: mark ?? accent,
    );
    _last = Duration.zero;
    if (!_ticker.isActive) _ticker.start();
  }

  void _handleStage() {
    if (_controller.stage.value == LaunchStage.closing) {
      _begin(_controller.scheme.surface);
    }
  }

  void _tick(Duration elapsed) {
    final seconds = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _controller.tick(seconds);
    if (!_controller.isOver) return;
    _ticker.stop();
    _painter = null;
  }

  Widget _picture(LaunchStage stage) {
    return ExcludeSemantics(
      child: IgnorePointer(
        ignoring: stage == LaunchStage.leaving,
        child: AbsorbPointer(
          child: RepaintBoundary(
            child: CustomPaint(painter: _painter, size: Size.infinite),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return EntranceScope(
      controller: _controller.entrance,
      child: LaunchScope(
        controller: _controller,
        child: ValueListenableBuilder(
          valueListenable: _controller.stage,
          builder: (context, stage, child) => Stack(
            textDirection: TextDirection.ltr,
            fit: StackFit.expand,
            children: [
              // not painted while covered, but still read out
              FadeTransition(
                opacity: AlwaysStoppedAnimation(
                  stage == LaunchStage.covered ? 0 : 1,
                ),
                alwaysIncludeSemantics: true,
                child: child,
              ),
              if (stage != LaunchStage.over) _picture(stage),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
