import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';
import 'package:numer_app/shared/widgets/figure_text.dart';
import 'package:numer_app/shared/widgets/spring_in.dart';

import '../parts/face_ring.dart';
import 'session_clock.dart';
import 'today_face_data.dart';

class TodayRing extends StatefulWidget {
  const TodayRing({
    super.key,
    required this.data,
    required this.size,
    this.showsClock = false,
  });

  final TodayFaceData data;
  final double size;

  // the small tile has no other place for a running session
  final bool showsClock;

  @override
  State<TodayRing> createState() => _TodayRingState();
}

class _TodayRingState extends State<TodayRing>
    with SingleTickerProviderStateMixin {
  late Map<String, RingArc> _to = widget.data.arcs;
  Map<String, RingArc> _from = const {};
  late final AnimationController _move = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _start();
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  void _start() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _move.value = 1;
      return;
    }
    _move.value = 0;
    _move.springTo(1, NumerSpring.sheet);
  }

  @override
  void didUpdateWidget(TodayRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.data.arcs;
    if (_same(next, _to)) return;
    _from = _at(_move.value);
    _to = next;
    _start();
  }

  bool _same(Map<String, RingArc> a, Map<String, RingArc> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

  // arcs grow from the top the first time and slide from where they were later
  Map<String, RingArc> _at(double t) => {
    for (final MapEntry(key: id, value: arc) in _to.entries)
      id: RingArc(
        _lerp(_from[id]?.start ?? 0, arc.start, t),
        _lerp(_from[id]?.sweep ?? 0, arc.sweep, t),
        arc.color,
      ),
  };

  double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final center = _center(context);
    return AnimatedBuilder(
      animation: _move,
      builder: (context, _) {
        final arcs = _at(_move.value).values.toList();
        final hasEnd = arcs.isNotEmpty && data.goalSeconds > 0;
        return FaceRing(
          size: widget.size,
          stroke: widget.size / 12,
          track: Theme.of(
            context,
          ).colorScheme.onSurface.withValues(alpha: 0.08),
          arcs: arcs,
          end: hasEnd ? arcs.last.start + arcs.last.sweep : null,
          isDone: data.isGoalReached,
          child: center,
        );
      },
    );
  }

  Widget _center(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = widget.data;
    final session = data.session;
    return SizedBox(
      width: widget.size * 0.76,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SpringIn(
            value: data.totalSeconds.toDouble(),
            builder: (context, seconds) => FigureText(
              parts: compactDurationParts(l10n, seconds.round()),
              numberStyle: context.text.figure,
              unitStyle: context.text.itemStrong,
              partGap: 5,
              alignment: Alignment.center,
            ),
          ),
          const SizedBox(height: 2),
          if (session != null && widget.showsClock)
            SessionClock(session: session, style: context.text.labelStrong)
          else
            // the ring is narrower this far below its middle
            SizedBox(
              width: widget.size * 0.6,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _goalLine(l10n),
                  style: context.text.label.copyWith(
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _goalLine(AppLocalizations l10n) {
    final data = widget.data;
    if (data.isGoalReached) return l10n.homeGoalReached;
    if (data.goalSeconds == 0) return l10n.today;
    return l10n.homeOf(formatDuration(l10n, data.goalSeconds));
  }
}
