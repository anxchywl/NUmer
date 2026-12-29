import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_app/app/app_state.dart';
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
import 'tour_arrival.dart';
import 'tour_gestures.dart';
import 'tour_guide.dart';
import 'tour_pace.dart';
import 'tour_stop.dart';

class TourLayer extends StatefulWidget {
  const TourLayer({
    super.key,
    required this.accent,
    this.own,
    required this.onFinished,
    this.modules = const [],
    this.hasGpa = true,
    this.autoplay = false,
  });

  final Color accent;
  final AppState? own;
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
  final _words = GlobalKey();
  final _stage = GlobalKey<TourStageState>();
  final _logo = LiquidMark();
  final _pace = TourPace();
  late final _wait = _pace.wait;
  late final _liquid = TourLiquid(this);
  late final _focus = TourFocus(
    _liquid,
    boundsOf: (shown) => _stage.currentState?.shown(shown),
  );
  late final _state = TourState(widget.accent, own: widget.own);
  late final _stops = tourStops(widget.modules);
  int _index = 0;
  int _beat = 0;
  int _version = 0;
  int? _queued;
  bool _busy = true;
  bool _background = false;
  bool _closing = false;
  bool _guide = false;
  bool _isAbove = false;
  bool _isSpeaking = true;
  int _spoken = 0;
  bool _showStage = true;
  bool _isDark = false;
  bool _isSample = false;
  Timer? _automatic;
  Rect? _action;
  TourCue? _cue;

  TourStop get _stop => _stops[_index];
  bool get _reduced => _liquid.reduced;
  (String, String) _wordsAt(int beat) =>
      _stop.words(AppLocalizations.of(context)!, beat, gpa: widget.hasGpa);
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
    _pace.isShort = _liquid.reduced;
    _state.localize(AppLocalizations.of(context)!);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final paused =
        state != AppLifecycleState.resumed &&
        state != AppLifecycleState.inactive;
    _background = paused;
    _liquid.pause(paused);
    if (paused) {
      _automatic?.cancel();
    } else if (!_busy && !_closing) {
      _plan();
    }
  }

  bool _current(int version) => mounted && !_closing && version == _version;

  Future<void> _start() async {
    final size = _box?.size;
    if (size == null) return;
    _liquid.begin(size);
    final version = _version;
    setState(() => _isDark = _isSample = true);
    await _wait(TourArrival.of(context).inMilliseconds + 150);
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
    setState(() => _isSpeaking = false);
    final leaves = old.tab != next.tab || next.isPushed;
    if (leaves) _focus.release();
    // a new screen holds up a frame, so it comes once nothing moves
    await _wait(360);
    if (!_current(version)) return;
    if (leaves) await stage.showBase(next.tab);
    if (!_current(version)) return;
    if (next.isPushed) {
      final anchor = await stage.reveal(stage.mark(next.door), scroll: true);
      if (!_current(version)) return;
      if (anchor != null) _focus.open(anchor, 25);
      await _wait(360);
      if (!_current(version)) return;
      _focus.release();
      await _wait(300);
      if (!_current(version)) return;
      await stage.showDoor(next);
      if (!_current(version)) return;
    }

    setState(() {
      _index = index;
      _beat = _spoken = 0;
    });
    await _wait(next.isPushed ? 420 : 120);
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
    _cue = cue;
    final area = stage.viewport;
    final said = _say(target);
    if (target != null) {
      _focus.show(cue, target, points: cue.press && !_reduced);
    } else if (area != null && _beat == 0) {
      _focus.open(area.deflate(12), cue.radius);
    }
    await said;
  }

  // the words change once their place is known, and fade when it is another one
  Future<void> _say(Rect? target) async {
    final screen = _box?.size;
    final height = _words.currentContext?.size?.height;
    if (screen == null || height == null) return;
    // the lower end is home, so each stop starts from there
    final isAbove = wordsStandAbove(
      target,
      screen,
      height,
      isAbove: _isAbove && _beat > 0,
    );
    if (isAbove != _isAbove) {
      setState(() => _guide = false);
      await _wait(260);
      if (!mounted || _closing) return;
    }
    setState(() {
      _isAbove = isAbove;
      _guide = _isSpeaking = true;
      _spoken = _beat;
    });
  }

  void _ready() {
    if (!mounted || _closing) return;
    _busy = false;
    final queued = _queued ?? 0;
    _queued = null;
    queued > 0 || queued < 0 && _index > 0 ? _move(queued) : _plan();
  }

  void _plan() {
    _automatic?.cancel();
    final more = _beat + 1 < tourBeats(_stop);
    if (_background || (!more && !widget.autoplay)) return;
    final isSaid = _beat > 0 && _wordsAt(_beat) == _wordsAt(_beat - 1);
    _automatic = Timer(
      tourPause(_stop, _beat, isSaid: isSaid, presses: _action != null),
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
    }
    if (_current(version)) await stage?.press(_cue, _action);
    if (mounted) _liquid.lift();
    if (!_current(version)) return;
    final covers = _cue?.covers ?? false;
    if (covers && _reduced) {
      await _wait(90);
      if (!_current(version)) return;
      _focus.release();
    }
    await _wait(covers ? 300 : 390);
    if (!_current(version)) return;
    setState(() => _beat++);
    await _frame(version);
    _ready();
  }

  Future<void> _finish({bool short = true}) async {
    if (_closing) return;
    _closing = true;
    _state.restoreAccent();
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
    setState(() => _isSample = false);
    await _wait(NumerMotion.slow.inMilliseconds);
    if (!mounted) return;
    setState(() => _showStage = false);
    _liquid.reveal();
    await _wait(430);
    if (mounted) widget.onFinished();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _automatic?.cancel();
    _pace.dispose();
    _liquid.dispose();
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (title, body) = _wordsAt(_spoken);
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
      child: TourGestures(
        onTap: (at) {
          if (_focus.target?.contains(at) ?? false) _advance();
        },
        onSwipe: _move,
        child: CustomMultiChildLayout(
          key: _root,
          delegate: TourLayout(hasStage: _showStage, isAbove: _isAbove),
          children: [
            if (_showStage)
              LayoutId(
                id: TourLayoutPart.stage,
                child: TourArrival.sample(
                  isShown: _isSample,
                  child: TourStage(
                    key: _stage,
                    state: _state,
                    modules: widget.modules,
                    hasGpa: widget.hasGpa,
                  ),
                ),
              ),
            LayoutId(
              id: TourLayoutPart.liquid,
              child: TourArrival.dark(
                isShown: _isDark,
                child: TourVeil(_liquid, _logo, _state),
              ),
            ),
            LayoutId(
              id: TourLayoutPart.guide,
              child: AnimatedOpacity(
                opacity: _guide ? 1 : 0,
                duration: NumerMotion.of(context, NumerMotion.slow),
                curve: Curves.easeInOut,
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
    key: _words,
    title: title,
    body: body,
    step: _index,
    count: _stops.length,
    isAbove: _isAbove,
    isSpeaking: _isSpeaking,
    onBack: _index == 0 ? null : () => _move(-1),
    onFinish: () => unawaited(_finish()),
    onNext: () => _move(1),
  );
}
