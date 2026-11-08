import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

import 'nudge_painter.dart';
import 'tab_presence.dart';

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
    this.isStill = false,
    this.isRefused = false,
    this.drawn = 22,
  });

  // how far the target reaches past the drawn finger
  static const double overhang = (_target - 22) / 2;

  final String name;
  final bool nudged;

  // also called while nudged, to say how long the wait is
  final VoidCallback? onTap;

  // only a member who has not studied is worth a poke
  final bool isStill;

  // a tap says why, so nothing flies off the finger
  final bool isRefused;
  final double drawn;

  @override
  State<NudgeButton> createState() => _NudgeButtonState();
}

class _NudgeButtonState extends State<NudgeButton>
    with TickerProviderStateMixin, TabPresence {
  late final _poke = AnimationController(vsync: this, duration: _pokeLength);
  late final _burst = AnimationController(vsync: this, duration: _burstLength);
  Timer? _next;

  bool get _still => MediaQuery.disableAnimationsOf(context);

  bool get _pokes =>
      !widget.nudged &&
      !widget.isStill &&
      !widget.isRefused &&
      widget.onTap != null &&
      !_still &&
      isPresent;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _plan(_firstPoke);
  }

  @override
  void onPresenceChanged() {
    if (_pokes != (_next != null)) _plan(_firstPoke);
  }

  @override
  void didUpdateWidget(NudgeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    onPresenceChanged();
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
    _next = null;
    if (!_pokes) return;
    _next = Timer(wait, () {
      _poke.forward(from: 0);
      _plan(_pokeEvery);
    });
  }

  void _tap() {
    if (!widget.nudged && !widget.isRefused && !_still) {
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
      touch: NumerTouch.nudge,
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
              drawn: widget.drawn,
            ),
          ),
        ),
      ),
    );
  }
}
