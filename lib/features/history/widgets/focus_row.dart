import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

const _height = 52.0;

// a value row whose name moves to the middle while its value is changed below
class FocusRow extends StatelessWidget {
  const FocusRow({
    super.key,
    required this.title,
    required this.value,
    required this.isOpen,
    required this.onTap,
    this.isMissing = false,
  });

  final String title;
  final String value;
  final bool isOpen;
  final VoidCallback onTap;

  // what it belongs to cannot be saved like this
  final bool isMissing;

  @override
  Widget build(BuildContext context) => NumerPressable(
    onTap: onTap,
    semanticLabel: '$title, $value',
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _height),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: isOpen ? 1 : 0),
        duration: NumerFocusFold.durationOf(context),
        curve: NumerMotion.enter,
        builder: _row,
      ),
    ),
  );

  Widget _row(BuildContext context, double open, Widget? _) {
    final scheme = Theme.of(context).colorScheme;
    final color = isMissing ? scheme.error : scheme.primary;
    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: AlignmentDirectional.lerp(
            AlignmentDirectional.centerStart,
            AlignmentDirectional.center,
            open,
          )!,
          child: Text(
            title,
            style: TextStyle.lerp(
              context.text.item,
              context.text.figureSmall,
              open,
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FractionallySizedBox(
            widthFactor: 0.6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: context.text.itemStrong.copyWith(
                color: color.withValues(alpha: 1 - open),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// folds and fades at once, what leaves can be seen going
class FadeFold extends StatelessWidget {
  const FadeFold({super.key, required this.hidden, required this.child});

  final bool hidden;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: NumerFocusFold.durationOf(context),
    switchInCurve: NumerMotion.enter,
    // the same height curve both ways, or the sheet would wobble
    switchOutCurve: NumerMotion.enter.flipped,
    layoutBuilder: (current, previous) => Stack(
      alignment: Alignment.topCenter,
      children: [...previous, ?current],
    ),
    transitionBuilder: (child, animation) => AnimatedBuilder(
      animation: animation,
      builder: (_, child) => ClipRect(
        clipper: const _HeightClipper(),
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: animation.value,
          child: child,
        ),
      ),
      child: FadeTransition(opacity: animation, child: child),
    ),
    child: hidden
        ? const SizedBox(key: ValueKey('away'), width: double.infinity)
        : SizedBox(
            key: const ValueKey('here'),
            width: double.infinity,
            child: child,
          ),
  );
}

// cuts what is folded, a row may still run on to the edges of the sheet
class _HeightClipper extends CustomClipper<Rect> {
  const _HeightClipper();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-size.width, 0, size.width * 2, size.height);

  @override
  bool shouldReclip(_HeightClipper oldClipper) => false;
}
