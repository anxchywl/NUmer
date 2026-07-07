import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../grid/home_tile_drag.dart';
import 'home_tour.dart';
import 'home_tour_bubble.dart';
import 'home_tour_light.dart';
import 'home_tour_place.dart';
import 'home_tour_targets.dart';
import 'home_tour_tip.dart';
import 'home_tour_touch.dart';

// a bubble that would cover its target takes the next smaller text
const _textLimits = [1.6, 1.3, 1.15, 1.0];
const _opening = 16.0;
const _plusTouch = 8.0;
const _bubbleRise = 8.0;
const _holdTime = Duration(milliseconds: 500);
const _holdBack = Duration(milliseconds: 260);

// the light and the bubble over the whole app, above the tab bar
class HomeTourLayer extends StatefulWidget {
  const HomeTourLayer({
    super.key,
    required this.tour,
    required this.isInFront,
    required this.onAdd,
  });

  final HomeTour tour;

  // false once another page or another tab covers home
  final bool Function() isInFront;
  final VoidCallback onAdd;

  @override
  State<HomeTourLayer> createState() => _HomeTourLayerState();
}

class _HomeTourLayerState extends State<HomeTourLayer>
    with TickerProviderStateMixin {
  late final _glide = AnimationController.unbounded(vsync: this, value: 1);
  late final _layer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
    reverseDuration: const Duration(milliseconds: 260),
  );
  late final _bubble = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    reverseDuration: const Duration(milliseconds: 160),
  );
  late final _held = AnimationController(
    vsync: this,
    duration: _holdTime,
    reverseDuration: _holdBack,
  );
  late final _bubbleOpacity = CurvedAnimation(
    parent: _bubble,
    curve: Curves.easeOut,
    reverseCurve: Curves.easeIn,
  );
  final _scope = FocusScopeNode(debugLabel: 'home tour');
  final _textKey = GlobalKey();
  final _heights = <(HomeTourStep, bool, double, double), double>{};

  HomeTourBeam? _beam;
  HomeTourSpot? _spot;
  HomeTourSpot? _bubbleSpot;
  (HomeTourStep, bool)? _lit;
  (HomeTourStep, bool)? _spoken;
  bool _spokeHint = false;
  bool _wasLeaving = false;

  HomeTour get _tour => widget.tour;

  @override
  void initState() {
    super.initState();
    _tour.addListener(_onTour);
    _layer.forward();
    WidgetsBinding.instance.addPostFrameCallback((time) {
      if (!mounted) return;
      // the page keeps the focus of a new layer, so it has to be asked for
      _scope.requestFocus();
      _watch(time);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _heights.clear();
  }

  @override
  void dispose() {
    _tour.removeListener(_onTour);
    _bubbleOpacity.dispose();
    _scope.dispose();
    for (final each in [_glide, _layer, _bubble, _held]) {
      each.dispose();
    }
    super.dispose();
  }

  // looks after every frame, so the light follows whatever moves the page
  void _watch(Duration _) {
    if (!mounted) return;
    _measure();
    if (mounted) WidgetsBinding.instance.addPostFrameCallback(_watch);
  }

  void _measure() {
    if (_tour.isLeaving || !_tour.isRunning) return;
    // a page that has left has no places on the screen to ask for
    final spot = widget.isInFront() ? _resolve() : null;
    if (spot == null) return _tour.interrupt();
    if (spot == _spot && _lit == _tour.lit) return;
    setState(() => _aim(spot));
  }

  HomeTourSpot? _resolve() {
    final media = MediaQuery.of(context);
    final scale = _tour.anchors.controller.viewport.scale;
    final found = homeTourTargets(_tour, scale);
    if (found == null) return null;
    final size = media.size;
    final screen = HomeTourScreen(
      size: size,
      safe: media.viewPadding,
      barTop: size.height - NumerTabBar.topOf(context),
    );
    late HomeTourSpot spot;
    for (final limit in _textLimits) {
      spot = placeHomeTour(
        targets: found.targets,
        radius: found.radius,
        screen: screen,
        heightOf: (width) => _heightOf(width, limit),
      ).withTextLimit(limit);
      if (spot.side != HomeTourSide.docked) break;
    }
    return spot;
  }

  double _heightOf(double width, double limit) {
    final (step, isMoving) = _tour.lit;
    final scaler = MediaQuery.textScalerOf(
      context,
    ).clamp(maxScaleFactor: limit);
    return _heights.putIfAbsent((
      step,
      isMoving,
      width,
      limit,
    ), () => homeTourBubbleHeight(context, _tour.lit, width, scaler));
  }

  void _aim(HomeTourSpot spot) {
    final isNew = _lit != _tour.lit;
    final beam = _beam;
    if (beam == null) {
      final wide = spot.light.inflate(_opening);
      _beam = HomeTourBeam(_tour.reduced ? spot.light : wide, spot.light);
      _run(HomeTourBeam(_beam!.from, spot.light), NumerSpring.glide);
    } else if (isNew) {
      final from = beam.at(_glide.value);
      _run(
        HomeTourBeam(from, spot.light, fades: _tour.reduced),
        NumerSpring.glide,
      );
    } else {
      // the page moved under the light, no second glide for that
      _beam = _glide.isAnimating
          ? HomeTourBeam(beam.from, spot.light, fades: beam.fades)
          : HomeTourBeam(spot.light, spot.light);
    }
    _spot = spot;
    _lit = _tour.lit;
    if (_tour.told == _lit) _bubbleSpot = spot;
  }

  void _run(HomeTourBeam beam, NumerSpring spring) {
    _beam = beam;
    _glide.value = 0;
    _tour.reduced
        ? _glide.animateTo(1, duration: NumerMotion.fast, curve: Curves.easeOut)
        : _glide.springTo(1, spring);
  }

  void _onTour() {
    if (!mounted) return;
    if (_tour.isLeaving && !_wasLeaving) _leave();
    _tour.isBubbleOn ? _bubble.forward() : _bubble.reverse();
    if (!_tour.reduced) {
      _tour.isHolding ? _held.forward() : _held.reverse();
    }
    setState(() {
      if (_tour.told == _lit && _tour.isBubbleOn) _bubbleSpot = _spot;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _speak());
  }

  void _leave() {
    _wasLeaving = true;
    _layer.reverse();
    final beam = _beam;
    if (_tour.reduced || beam == null) return;
    final all = RRect.fromRectAndRadius(
      (Offset.zero & MediaQuery.sizeOf(context)).inflate(60),
      Radius.zero,
    );
    _run(HomeTourBeam(beam.at(_glide.value), all), NumerSpring.exit);
  }

  void _speak() {
    if (!mounted || !_tour.isBubbleOn) return;
    if (_spoken != _tour.told) {
      _spoken = _tour.told;
      _textKey.currentContext?.findRenderObject()?.sendSemanticsEvent(
        const FocusSemanticEvent(),
      );
    } else if (_tour.hasHint && !_spokeHint) {
      final l10n = AppLocalizations.of(context)!;
      SemanticsService.sendAnnouncement(
        View.of(context),
        HomeTourTip.of(l10n, _tour.told, hint: true).body,
        Directionality.of(context),
      );
    }
    _spokeHint = _tour.hasHint;
  }

  Rect? get _open {
    final target = _spot?.target;
    if (target == null || _lit != _tour.lit) return null;
    // while it is moved the light is wider than the tile that answers
    if (_tour.wantsTile) return _tour.anchors.tileRect(_tour.tileId!);
    return _tour.wantsPlus ? target.inflate(_plusTouch) : null;
  }

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: BlockSemantics(
      blocking: !_tour.isLeaving,
      child: Semantics(
        scopesRoute: !_tour.isLeaving,
        explicitChildNodes: true,
        onDismiss: _tour.skip,
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): _tour.skip,
          },
          child: FocusScope(
            node: _scope,
            child: HomeTourTouch(
              isOn: !_tour.isLeaving,
              open: _open,
              slop: homeDragSlop,
              onDown: _tour.touchDown,
              onLost: _tour.touchLost,
              child: Builder(builder: _stack),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _stack(BuildContext context) {
    final spot = _spot;
    final bubbleSpot = _bubbleSpot;
    if (spot == null) return const SizedBox.expand();
    return Stack(
      children: [
        Positioned.fill(child: _lights(context, spot)),
        if (!_tour.step.isTask && !_tour.isLeaving)
          Positioned.fromRect(
            rect: spot.light.outerRect,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: _tour.next,
            ),
          ),
        if (bubbleSpot != null) _tip(bubbleSpot),
      ],
    );
  }

  Widget _lights(BuildContext context, HomeTourSpot spot) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: FadeTransition(
        opacity: _layer.drive(CurveTween(curve: NumerMotion.enter)),
        child: RepaintBoundary(
          child: CustomPaint(
            painter: HomeTourLightPainter(
              beam: _beam!,
              progress: _glide,
              scheme: scheme,
            ),
            foregroundPainter:
                _tour.step == HomeTourStep.move && !_tour.isMoving
                ? HomeTourRingPainter(
                    shape: spot.ring,
                    held: _held,
                    color: scheme.primary,
                  )
                : null,
          ),
        ),
      ),
    );
  }

  Widget _tip(HomeTourSpot spot) => Positioned.fromRect(
    rect: spot.bubble,
    child: IgnorePointer(
      ignoring: !_tour.isBubbleOn,
      child: AnimatedBuilder(
        animation: _bubble,
        builder: (context, child) => Transform.translate(
          offset: Offset(
            0,
            _tour.reduced
                ? 0
                : _bubbleRise *
                      (1 - NumerMotion.enter.transform(_bubble.value)),
          ),
          child: child,
        ),
        child: FadeTransition(
          opacity: _bubbleOpacity,
          // read out from its first frame, when it is still clear
          alwaysIncludeSemantics: _tour.isBubbleOn,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: spot.textLimit,
            child: HomeTourBubble(
              tour: _tour,
              spot: spot,
              textKey: _textKey,
              onAdd: widget.onAdd,
            ),
          ),
        ),
      ),
    ),
  );
}
