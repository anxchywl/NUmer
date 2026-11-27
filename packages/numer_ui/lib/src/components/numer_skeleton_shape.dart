import 'dart:async';

import 'package:flutter/material.dart';

import '../tokens/numer_motion.dart';
import '../tokens/numer_radius.dart';
import '../tokens/numer_text.dart';
import '../tokens/numer_tile_text.dart';
import 'numer_form_field.dart';
import 'numer_pending.dart';
import 'numer_switch_row.dart';

const _delay = Duration(milliseconds: 300);
const _boxAlpha = 0.08;

// of a line of text, about as high as its letters
const _letters = 0.7;

// the room of the content from the first frame, its boxes are only seen after a while
class NumerSkeletonShape extends StatefulWidget {
  const NumerSkeletonShape({super.key, required this.child});

  final Widget child;

  @override
  State<NumerSkeletonShape> createState() => _NumerSkeletonShapeState();
}

class _NumerSkeletonShapeState extends State<NumerSkeletonShape> {
  static final _seen = <_NumerSkeletonShapeState>{};

  Timer? _timer;
  bool _isVisible = false;
  bool _isFirst = true;

  // null outside of a page
  ModalRoute<Object?>? _route;
  bool _isOnScreen = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    _isOnScreen = TickerMode.of(context);
    if (!_isFirst) return;
    _isFirst = false;
    // the next step of the same wait goes on instead of starting over
    if (_seen.any((other) => other._isOnScreen && other._route == _route)) {
      _show();
    } else {
      _timer = Timer(_delay, () => setState(_show));
    }
  }

  void _show() {
    _isVisible = true;
    _seen.add(this);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _seen.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => NumerPending(
    child: ExcludeSemantics(
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: _isVisible ? 1 : 0,
          duration: NumerMotion.of(context, NumerMotion.base),
          child: widget.child,
        ),
      ),
    ),
  );
}

// a picture, a circle or a control that is still missing, as large as its parent lets it without a size
class NumerSkeletonBox extends StatelessWidget {
  const NumerSkeletonBox({
    super.key,
    this.width,
    this.height,
    this.radius = NumerRadius.sm,
  });

  const NumerSkeletonBox.circle(double size, {super.key})
    : width = size,
      height = size,
      radius = NumerRadius.full;

  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.onSurface.withValues(alpha: _boxAlpha),
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
  );
}

// one line of a text, exactly as high as the text will be
class NumerSkeletonLine extends StatelessWidget {
  const NumerSkeletonLine(
    this.style, {
    super.key,
    this.width,
    this.share = 1,
    this.alignment = AlignmentDirectional.centerStart,
  });

  final TextStyle? style;

  // null takes a share of the room instead
  final double? width;
  final double share;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final width = this.width;
    return SizedBox(
      width: width ?? double.infinity,
      child: Stack(
        children: [
          // an empty line keeps the height and the baseline
          Text(' ', maxLines: 1, style: style),
          Positioned.fill(
            // keeps the width even where the parent stretches the line
            child: Align(
              alignment: alignment,
              child: FractionallySizedBox(
                widthFactor: width == null ? share : null,
                heightFactor: _letters,
                child: NumerSkeletonBox(width: width),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// a filled field of a form without its label
class NumerSkeletonField extends StatelessWidget {
  const NumerSkeletonField({super.key, this.lines = 1});

  final int lines;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: numerFieldInset),
        child: SizedBox(
          width: double.infinity,
          child: Text('\n' * (lines - 1), style: context.text.heading),
        ),
      ),
      const Positioned.fill(child: NumerSkeletonBox(radius: NumerRadius.field)),
    ],
  );
}

// a NumerSwitchRow whose value is still missing
class NumerSkeletonSwitch extends StatelessWidget {
  const NumerSkeletonSwitch({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: numerSwitchRowHeight,
    child: Row(
      children: [
        Expanded(child: NumerSkeletonLine(context.text.itemStrong, share: 0.6)),
        const NumerSkeletonBox(width: 52, height: 32, radius: NumerRadius.full),
      ],
    ),
  );
}
