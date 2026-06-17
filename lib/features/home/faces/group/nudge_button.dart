import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

import 'nudge_painter.dart';

const double _target = 48;
const double _usedOpacity = 0.35;

// a double poke, then a rest without frames until the next one
const _pokeLength = Duration(milliseconds: 504);
const _firstPoke = Duration(seconds: 1);
const _pokeEvery = Duration(milliseconds: 2800);
const _burstLength = Duration(milliseconds: 600);

class NudgeButton extends StatefulWidget {
  const NudgeButton({
    super.key,
    required this.name,
    required this.nudged,
    required this.onTap,
  });

  // how far the target reaches past the drawn finger
  static const double overhang = (_target - 22) / 2;

  final String name;
  final bool nudged;

  // also called while nudged, to say how long the wait is
  final VoidCallback? onTap;

  @override
  State<NudgeButton> createState() => _NudgeButtonState();
}

class _NudgeButtonState extends State<NudgeButton>
    with TickerProviderStateMixin {
  late final _poke = AnimationController(vsync: this, duration: _pokeLength);
  late final _burst = AnimationController(vsync: this, duration: _burstLength);
  Timer? _next;

  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _plan(_firstPoke);
  }

  @override
  void didUpdateWidget(NudgeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nudged != widget.nudged ||
        (oldWidget.onTap == null) != (widget.onTap == null)) {
      _plan(_firstPoke);
    }
  }

  @override
  void dispose() {
    _next?.cancel();
    _poke.dispose();
    _burst.dispose();
    super.dispose();
  }

  void _plan(Duration wait) {
    _next?.cancel();
    if (widget.nudged || widget.onTap == null || _still) return;
    _next = Timer(wait, () {
      _poke.forward(from: 0);
      _plan(_pokeEvery);
    });
  }

  void _tap() {
    if (!widget.nudged && !_still) {
      _poke.value = 0;
      _burst.forward(from: 0);
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return NumerPressable(
      onTap: widget.onTap == null ? null : _tap,
      semanticLabel: widget.nudged
          ? l10n.homeNudged(widget.name)
          : l10n.homeNudge(widget.name),
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: Listenable.merge([_poke, _burst]),
          builder: (context, _) => CustomPaint(
            size: const Size.square(_target),
            painter: NudgePainter(
              poke: _burst.isAnimating
                  ? sin(pi * min(1, _burst.value * 3))
                  : sin(2 * pi * _poke.value).abs(),
              burst: _burst.value,
              color: scheme.onSurface,
              accent: scheme.primary,
              quiet: scheme.onSurfaceVariant,
              // the finger dims once the particles are on their way
              inkOpacity: !widget.nudged
                  ? 1
                  : _burst.isAnimating
                  ? 1 - (1 - _usedOpacity) * max(0, 2 * _burst.value - 1)
                  : _usedOpacity,
              showRays: !widget.nudged,
            ),
          ),
        ),
      ),
    );
  }
}
