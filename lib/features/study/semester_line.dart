import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'semester_curve.dart';
import 'semester_dot.dart';

const semesterLineHeight = 148.0;
const _slot = 94.0;
const _edge = 7.0;
const _top = 48.0;
const _bottom = 94.0;
const _dot = 12.0;

// how much of the line around the dot takes hold of it
const _reach = 56.0;

// a dot held this close to the edge carries the line on
const _pullZone = 44.0;
const _pullSpeed = 320.0;
const _maxTextScale = 1.15;

// two semesters this close still look close
const _smallestSpan = 0.4;

// the gpa of every semester on one line, the oldest first
class SemesterLine extends StatefulWidget {
  const SemesterLine({
    super.key,
    required this.semesters,
    required this.chosen,
    required this.drawn,
    required this.onPick,
    required this.onSettled,
  });

  // newest first, as the grades hold them
  final List<SemesterResult> semesters;
  final String chosen;

  // how much of the line is drawn
  final Animation<double> drawn;
  final ValueChanged<String> onPick;

  // the finger is up and the choice stands
  final VoidCallback onSettled;

  @override
  State<SemesterLine> createState() => _SemesterLineState();
}

class _SemesterLineState extends State<SemesterLine>
    with TickerProviderStateMixin {
  ScrollController? _scroll;

  late final List<SemesterResult> _shown = widget.semesters.reversed.toList();
  late final List<double?> _heights = _placed(_shown);

  // where the dot is, counted in semesters
  late final AnimationController _dotAt;

  // carries the line on while the dot is held at its edge
  late final Ticker _pull;
  double _pullBy = 0;
  Duration _pulledAt = Duration.zero;

  // where the finger holds the dot, null while nobody does
  double? _held;

  int get _index =>
      math.max(0, _shown.indexWhere((s) => s.id == widget.chosen));

  @override
  void initState() {
    super.initState();
    _dotAt = AnimationController.unbounded(
      vsync: this,
      value: _index.toDouble(),
    );
    _pull = createTicker(_onPull);
  }

  @override
  void didUpdateWidget(SemesterLine oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chosen != widget.chosen && _held == null) _rest();
  }

  @override
  void dispose() {
    _pull.dispose();
    _dotAt.dispose();
    _scroll?.dispose();
    super.dispose();
  }

  void _glide(double to, NumerSpring spring) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _dotAt.value = to;
    } else {
      _dotAt.springTo(to, spring, velocity: _dotAt.velocity);
    }
  }

  void _rest() {
    _glide(_index.toDouble(), NumerSpring.reflow);
    final scroll = _scroll;
    if (scroll == null || !scroll.hasClients) return;
    if (scroll.position.maxScrollExtent <= 0) return;
    final to = _offsetOf(_index, scroll.position.viewportDimension);
    if (MediaQuery.disableAnimationsOf(context)) {
      scroll.jumpTo(to);
    } else {
      scroll.animateTo(
        to,
        duration: const Duration(milliseconds: 420),
        curve: NumerMotion.enter,
      );
    }
  }

  void _hold(double at) {
    final held = at.clamp(0.0, _shown.length - 1.0);
    if (_held == null) {
      // a choice made just before no longer folds the line
      widget.onPick(widget.chosen);
      setState(() => _held = held);
    } else {
      _held = held;
    }
    _glide(held, NumerSpring.follow);
    final id = _shown[held.round()].id;
    if (id == widget.chosen) return;
    HapticFeedback.selectionClick();
    widget.onPick(id);
  }

  void _letGo() {
    if (_held == null) return;
    _pull.stop();
    setState(() => _held = null);
    _rest();
    widget.onSettled();
  }

  void _dragDot(DragUpdateDetails details) {
    _hold((_held ?? _index.toDouble()) + details.delta.dx / _slot);
    final position = _scroll!.position;
    final x = _edge + (_held! + 0.5) * _slot - position.pixels;
    _pullBy = x < _pullZone
        ? -1
        : x > position.viewportDimension - _pullZone
        ? 1
        : 0;
    if (_pullBy == 0) {
      _pull.stop();
    } else if (!_pull.isActive) {
      _pulledAt = Duration.zero;
      _pull.start();
    }
  }

  void _onPull(Duration elapsed) {
    final seconds = (elapsed - _pulledAt).inMicroseconds / 1e6;
    _pulledAt = elapsed;
    final position = _scroll!.position;
    final to = (position.pixels + _pullBy * _pullSpeed * seconds).clamp(
      0.0,
      position.maxScrollExtent,
    );
    final moved = to - position.pixels;
    if (moved == 0) return;
    position.jumpTo(to);
    _hold(_held! + moved / _slot);
  }

  // the chosen one goes to the middle, as far as the line reaches
  double _offsetOf(int index, double width) =>
      (_edge + (index + 0.5) * _slot - width / 2).clamp(
        0,
        math.max(0, _shown.length * _slot + _edge * 2 - width),
      );

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: _maxTextScale,
    child: SizedBox(
      height: semesterLineHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final needed = _shown.length * _slot + _edge * 2;
          if (needed <= width) {
            return _whole(width, (width - _edge * 2) / _shown.length);
          }
          _scroll ??= ScrollController(
            initialScrollOffset: _offsetOf(_index, width),
          );
          return SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: _line(needed, _slot, isScrolled: true),
          );
        },
      ),
    ),
  );

  // nothing scrolls, so the dot comes to the finger from anywhere
  Widget _whole(double width, double slot) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onHorizontalDragUpdate: (details) =>
        _hold((details.localPosition.dx - _edge) / slot - 0.5),
    onHorizontalDragEnd: (_) => _letGo(),
    onHorizontalDragCancel: _letGo,
    child: _line(width, slot, isScrolled: false),
  );

  Widget _line(double width, double slot, {required bool isScrolled}) {
    final colors = Theme.of(context).colorScheme;
    double across(num index) => _edge + (index + 0.5) * slot;
    final curve = SemesterCurve([
      for (final (index, height) in _heights.indexed)
        if (height != null) Offset(across(index), height),
    ], _bottom);
    return SizedBox(
      width: width,
      height: semesterLineHeight,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: SemesterCurvePainter(
                curve: curve,
                drawn: widget.drawn,
                color: colors.primary.withValues(alpha: 0.38),
              ),
            ),
          ),
          for (var i = 0; i < _shown.length; i++)
            Positioned(
              left: _edge + i * slot,
              width: slot,
              top: 0,
              bottom: 0,
              child: _Stop(
                semester: _shown[i],
                height: curve.heightAt(across(i)),
                isChosen: i == _index,
                drawn: widget.drawn.drive(
                  CurveTween(curve: Interval(0.5 * i / _shown.length, 1)),
                ),
                onTap: () {
                  widget.onPick(_shown[i].id);
                  widget.onSettled();
                },
              ),
            ),
          AnimatedBuilder(
            animation: _dotAt,
            builder: (context, dot) {
              final x = across(_dotAt.value.clamp(0, _shown.length - 1));
              return Positioned(
                left: x - _reach / 2,
                top: curve.heightAt(x) - semesterDotAbove,
                width: _reach,
                child: dot!,
              );
            },
            child: isScrolled
                ? GestureDetector(
                    // a tap still belongs to the semester under it
                    behavior: HitTestBehavior.translucent,
                    onHorizontalDragUpdate: _dragDot,
                    onHorizontalDragEnd: (_) => _letGo(),
                    onHorizontalDragCancel: _letGo,
                    child: _heldDot(),
                  )
                : _heldDot(),
          ),
        ],
      ),
    );
  }

  Widget _heldDot() => IgnorePointer(
    child: SemesterDot(
      gpa: _shown[_index].gpa,
      isHeld: _held != null,
      drawn: widget.drawn,
    ),
  );
}

// null for a semester that has no gpa and gives the line no point
List<double?> _placed(List<SemesterResult> semesters) {
  final known = [for (final semester in semesters) ?semester.gpa];
  if (known.isEmpty) return List.filled(semesters.length, null);
  final low = known.reduce(math.min);
  final high = known.reduce(math.max);
  final span = math.max(_smallestSpan, high - low);
  final base = (low + high - span) / 2;
  return [
    for (final semester in semesters)
      if (semester.gpa case final gpa?)
        _bottom - (gpa - base) / span * (_bottom - _top)
      else
        null,
  ];
}

class _Stop extends StatelessWidget {
  const _Stop({
    required this.semester,
    required this.height,
    required this.isChosen,
    required this.drawn,
    required this.onTap,
  });

  final SemesterResult semester;
  final double height;
  final bool isChosen;
  final Animation<double> drawn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final gpa = semester.gpa;
    final name = semesterTitle(l10n, semester);
    final figure = gpa == null ? null : formatGpa(l10n.localeName, gpa);
    return NumerPressable(
      onTap: onTap,
      selected: isChosen,
      semanticLabel: [name, figure ?? l10n.homeGpaNone].join(', '),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: height - _dot / 2,
            child: ScaleTransition(
              scale: drawn,
              child: Container(
                width: _dot,
                height: _dot,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.primaryContainer,
                ),
              ),
            ),
          ),
          Positioned(
            left: 2,
            right: 2,
            bottom: 14,
            child: Text(
              name,
              maxLines: 1,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: context.text.label.copyWith(
                color: isChosen ? colors.primary : colors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
