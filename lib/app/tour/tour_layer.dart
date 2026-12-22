import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';

import '../launch/liquid_mark.dart';
import 'liquid/tour_focus.dart';
import 'liquid/tour_liquid.dart';
import 'liquid/tour_painter.dart';
import 'stage/sample_state.dart';
import 'stage/tour_direction.dart';
import 'stage/tour_stage.dart';
import 'tour_guide.dart';
import 'tour_stop.dart';

class TourLayer extends StatefulWidget {
  const TourLayer({
    super.key,
    required this.accent,
    required this.onFinished,
    this.modules = const [],
    this.hasGpa = true,
    this.autoplay = false,
  });

  final Color accent;
  final List<ModuleDescriptor> modules;
  final bool hasGpa;
  final bool autoplay;
  final VoidCallback onFinished;

  @override
  State<TourLayer> createState() => _TourLayerState();
}

class _TourLayerState extends State<TourLayer>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _root = GlobalKey();
  final _stage = GlobalKey<TourStageState>();
  final _logo = LiquidMark();
  final _delays = <Timer, Completer<void>>{};
  late final _liquid = TourLiquid(this);
  late final _focus = TourFocus(
    _liquid,
    boundsOf: (shown) => _stage.currentState?.shown(shown),
  );
  late final _state = TourState(widget.accent);
  late final _stops = tourStops(widget.modules);
  int _index = 0;
  int _beat = 0;
  int _version = 0;
  int? _queued;
  bool _busy = true;
  bool _closing = false;
  bool _guide = false;
  bool _showStage = true;
  Timer? _automatic;
  Rect? _action;
  bool _covers = false;
  double _swipe = 0;

  TourStop get _stop => _stops[_index];
  bool get _reduced => _liquid.reduced;
  RenderBox? get _box => _root.currentContext?.findRenderObject() as RenderBox?;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_start());
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _liquid.reduced = MediaQuery.disableAnimationsOf(context);
    _state.localize(AppLocalizations.of(context)!, widget.accent);
  }

  bool _background = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final paused =
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached;
    _background = paused;
    _liquid.pause(paused);
    if (paused) {
      _automatic?.cancel();
    } else if (!_busy && !_closing) {
      _plan();
    }
  }

  Future<void> _wait(int milliseconds) {
    final completer = Completer<void>();
    final duration = Duration(
      milliseconds: _reduced ? (milliseconds * 0.4).round() : milliseconds,
    );
    final timer = Timer(duration, () {
      _delays.removeWhere((_, value) => value == completer);
      completer.complete();
    });
    _delays[timer] = completer;
    return completer.future;
  }

  bool _current(int version) => mounted && !_closing && version == _version;

  Future<void> _start() async {
    final size = _box?.size;
    if (size == null) return;
    _liquid.begin(size);
    final version = _version;
    await _wait(250);
    if (!_current(version)) return;
    if (!_reduced) {
      final dot = TourLiquid.dotOf(size);
      _liquid.drop(dot + const Offset(40, -66));
    }
    _liquid.leaveMark();
    setState(() => _guide = true);
    await _wait(440);
    if (!_current(version)) return;
    await _frame(version);
    _ready();
  }

  void _move(int by) {
    if (_closing) return;
    if (_busy) {
      _queued = by;
      return;
    }
    final next = _index + by;
    if (next < 0) return;
    if (next == _stops.length) {
      unawaited(_finish(short: false));
      return;
    }
    unawaited(_visit(next));
  }

  Future<void> _visit(int index) async {
    final stage = _stage.currentState;
    if (stage == null) return;
    final old = _stop;
    final next = _stops[index];
    final version = ++_version;
    _automatic?.cancel();
    _busy = true;
    if (old.isPushed || old.tab != next.tab || next.isPushed) {
      _focus.release();
      await stage.showBase(next.tab);
      if (!_current(version)) return;
    }
    if (next.isPushed) {
      final mark = next.isModule ? 'campus-${next.name}' : 'home-avatar';
      final anchor = await stage.reveal(stage.mark(mark), scroll: true);
      if (!_current(version)) return;
      if (anchor != null) _focus.open(anchor, 25);
      await _wait(360);
      if (!_current(version)) return;
      _focus.release();
      await stage.showDoor(next);
      if (!_current(version)) return;
    }

    if (next == TourStop.streak) _state.showStreak(12);
    if (next == TourStop.settings) await _state.setAccentColor(widget.accent);
    if (!_current(version)) return;

    setState(() {
      _index = index;
      _beat = 0;
    });
    await _wait(next.isPushed ? 420 : 300);
    if (!_current(version)) return;
    await _frame(version);
    _ready();
  }

  Future<void> _frame(int version) async {
    final stage = _stage.currentState;
    if (stage == null) return;
    final cue = await stage.settled(_stop, _beat);
    if (!_current(version)) return;
    _liquid.stir();
    final target = await stage.reveal(cue.target, scroll: cue.scroll);
    if (!_current(version)) return;
    _action = cue.press ? target : null;
    _covers = cue.covers;
    final area = stage.viewport;
    if (target != null) {
      final points = cue.press && !_reduced;
      _focus.open(target, cue.radius, shown: cue.target, points: points);
    } else if (area != null && _beat == 0) {
      _focus.open(
        Rect.fromLTRB(
          area.left + 12,
          area.top + 12,
          area.right - 12,
          area.bottom - 12,
        ),
        cue.radius,
      );
    }
  }

  void _ready() {
    if (!mounted || _closing) return;
    _busy = false;
    final queued = _queued;
    _queued = null;
    if (queued != null && (_index > 0 || queued > 0)) {
      _move(queued);
    } else {
      _plan();
    }
  }

  void _plan() {
    _automatic?.cancel();
    final more = _beat + 1 < tourBeats(_stop);
    if (_background || (!more && !widget.autoplay)) return;
    _automatic = Timer(
      Duration(milliseconds: _action != null ? 1000 : (more ? 1350 : 2450)),
      _advance,
    );
  }

  void _advance() {
    if (_busy || _closing) return;
    if (_beat + 1 >= tourBeats(_stop)) {
      _move(1);
    } else {
      unawaited(_act());
    }
  }

  Future<void> _act() async {
    final version = _version;
    _automatic?.cancel();
    _busy = true;
    final stage = _stage.currentState;
    if (_action != null && !_reduced) {
      _liquid.push();
      await _wait(150);
      _liquid.lift();
      if (!_current(version)) return;
    }
    stage?.tap(_action);
    if (_stop == TourStop.streak) _state.showStreak(13);
    if (_covers && _reduced) {
      await _wait(90);
      if (!_current(version)) return;
      _focus.release();
    }
    await _wait(_covers ? 300 : 390);
    if (!_current(version)) return;
    setState(() => _beat++);
    await _frame(version);
    _ready();
  }

  Future<void> _finish({bool short = true}) async {
    if (_closing) return;
    _closing = true;
    _automatic?.cancel();
    setState(() => _guide = false);
    final was = _focus.target;
    _focus.rest();
    final box = _box;
    if (box != null && was != null && !_reduced) {
      _liquid.drop(box.globalToLocal(was.center));
      await _wait(short ? 180 : 430);
    }
    if (!mounted) return;
    final size = _box?.size;
    if (size != null) _liquid.returnToMark(size);
    await _wait(short ? 420 : 650);
    if (!mounted) return;
    _liquid.land();
    setState(() => _showStage = false);
    await _wait(210);
    if (!mounted) return;
    _liquid.reveal();
    await _wait(430);
    if (mounted) widget.onFinished();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _automatic?.cancel();
    for (final entry in _delays.entries) {
      entry.key.cancel();
      entry.value.complete();
    }
    _delays.clear();
    _liquid.dispose();
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context)!;
    final (title, body) = _stop.words(words, _beat, gpa: widget.hasGpa);
    final scheme = Theme.of(context).colorScheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (popped) return;
        if (_index > 0) {
          _move(-1);
        } else {
          unawaited(_finish());
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapUp: (details) {
          if (_focus.target?.contains(details.globalPosition) ?? false) {
            _advance();
          }
        },
        dragStartBehavior: DragStartBehavior.down,
        onHorizontalDragStart: (_) => _swipe = 0,
        onHorizontalDragUpdate: (details) => _swipe += details.delta.dx,
        onHorizontalDragEnd: (_) {
          if (_swipe.abs() >= 42) _move(_swipe < 0 ? 1 : -1);
        },
        child: CustomMultiChildLayout(
          key: _root,
          delegate: TourLayout(hasStage: _showStage),
          children: [
            if (_showStage)
              LayoutId(
                id: TourLayoutPart.stage,
                child: TourStage(
                  key: _stage,
                  state: _state,
                  modules: widget.modules,
                  hasGpa: widget.hasGpa,
                ),
              ),
            LayoutId(
              id: TourLayoutPart.liquid,
              child: IgnorePointer(
                child: ListenableBuilder(
                  listenable: _state,
                  builder: (context, _) => CustomPaint(
                    painter: TourPainter(
                      _liquid,
                      NumerTheme.build(
                        seed: _state.accentColor,
                        brightness: scheme.brightness,
                      ).colorScheme,
                      _logo,
                    ),
                  ),
                ),
              ),
            ),
            LayoutId(
              id: TourLayoutPart.guide,
              child: AnimatedOpacity(
                opacity: _guide ? 1 : 0,
                duration: NumerMotion.of(context, NumerMotion.slow),
                child: Material(
                  type: MaterialType.transparency,
                  child: _controls(title, body),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _controls(String title, String body) => TourGuide(
    title: title,
    body: body,
    step: _index,
    count: _stops.length,
    onBack: _index == 0 ? null : () => _move(-1),
    onFinish: () => unawaited(_finish()),
    onNext: () => _move(1),
  );
}
