import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'home_tour.dart';
import 'home_tour_place.dart';
import 'home_tour_tip.dart';

const _topRow = 48.0;
const _arrow = 28.0;
const _dot = 6.0;
const _pointer = 8.0;

// brings the drawn arrows, not their touch targets, in line with the text
const _rowSide = 3.0;
const _skipSide = NumerSpace.lg - _rowSide;

double homeTourBubbleHeight(
  BuildContext context,
  (HomeTourStep, bool) told,
  double width,
  TextScaler scaler,
) =>
    NumerSpace.sm +
    _topRow +
    NumerSpace.xs +
    homeTourTextHeight(context, told, width - NumerSpace.lg * 2, scaler) +
    NumerSpace.lg;

class HomeTourBubble extends StatelessWidget {
  const HomeTourBubble({
    super.key,
    required this.tour,
    required this.spot,
    required this.textKey,
    required this.onAdd,
  });

  final HomeTour tour;
  final HomeTourSpot spot;
  final Key textKey;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final fill = isDark
        ? scheme.surfaceContainerHigh
        : scheme.surfaceContainerLow;
    final x = (spot.light.center.dx - spot.bubble.left).clamp(
      NumerSpace.xl,
      spot.bubble.width - NumerSpace.xl,
    );
    final points =
        spot.side == HomeTourSide.below || spot.side == HomeTourSide.above;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(NumerRadius.lg),
              border: isDark ? Border.all(color: scheme.outlineVariant) : null,
            ),
            child: _content(context, scheme),
          ),
        ),
        if (points)
          Positioned(
            left: x - _pointer,
            top: spot.side == HomeTourSide.below ? 1 - _pointer : null,
            bottom: spot.side == HomeTourSide.above ? 1 - _pointer : null,
            child: CustomPaint(
              size: const Size(_pointer * 2, _pointer),
              painter: _PointerPainter(
                fill,
                isDown: spot.side == HomeTourSide.above,
              ),
            ),
          ),
      ],
    );
  }

  Widget _content(BuildContext context, ColorScheme scheme) {
    final l10n = AppLocalizations.of(context)!;
    final tip = HomeTourTip.of(l10n, tour.told, hint: tour.hasHint);
    final at = tour.told.$1.index + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: NumerSpace.sm),
        _row(context, scheme),
        const SizedBox(height: NumerSpace.xs),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
          child: Semantics(
            key: textKey,
            container: true,
            excludeSemantics: true,
            label:
                '${l10n.homeTourTip(at, HomeTourStep.values.length)}. '
                '${tip.title}. ${tip.body}',
            child: HomeTourText(tip: tip),
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, ColorScheme scheme) {
    final l10n = AppLocalizations.of(context)!;
    final material = MaterialLocalizations.of(context);
    final step = tour.told.$1;
    final leading = step == HomeTourStep.widgets
        ? _skip(context, scheme, l10n.skip)
        : _arrowButton(
            Icons.arrow_back_rounded,
            material.backButtonTooltip,
            scheme,
            tour.back,
          );
    final trailing = switch (step) {
      HomeTourStep.move => HomeTourSpokenAction(
        label: l10n.homeTourMoveForMe,
        onTap: tour.moveForMe,
      ),
      HomeTourStep.add => HomeTourSpokenAction(
        label: l10n.homeAddWidget,
        onTap: onAdd,
      ),
      _ => _arrowButton(
        Icons.arrow_forward_rounded,
        material.continueButtonLabel,
        scheme,
        tour.next,
      ),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _rowSide),
      child: SizedBox(
        height: _topRow,
        child: Row(
          children: [
            Expanded(
              child: Align(alignment: Alignment.centerLeft, child: leading),
            ),
            _dots(scheme, step),
            Expanded(
              child: Align(alignment: Alignment.centerRight, child: trailing),
            ),
          ],
        ),
      ),
    );
  }

  Widget _skip(BuildContext context, ColorScheme scheme, String label) =>
      NumerPressable(
        onTap: tour.skip,
        child: Container(
          height: _topRow,
          padding: const EdgeInsets.symmetric(horizontal: _skipSide),
          // a long word shrinks before it reaches the dots
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: context.text.itemStrong.copyWith(color: scheme.primary),
            ),
          ),
        ),
      );

  Widget _arrowButton(
    IconData icon,
    String label,
    ColorScheme scheme,
    VoidCallback onTap,
  ) => NumerIconAction(
    tooltip: label,
    onPressed: onTap,
    icon: Icon(icon, size: _arrow, color: scheme.primary),
  );

  Widget _dots(ColorScheme scheme, HomeTourStep step) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: _dot,
    children: [
      for (final each in HomeTourStep.values)
        SizedBox.square(
          dimension: _dot,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: each == step
                  ? scheme.primary
                  : scheme.onSurfaceVariant.withValues(alpha: 0.38),
            ),
          ),
        ),
    ],
  );
}

// does the task of a step for a screen reader or a keyboard, a finger does it itself
class HomeTourSpokenAction extends StatefulWidget {
  const HomeTourSpokenAction({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  State<HomeTourSpokenAction> createState() => _HomeTourSpokenActionState();
}

class _HomeTourSpokenActionState extends State<HomeTourSpokenAction> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: widget.label,
    onTap: widget.onTap,
    child: FocusableActionDetector(
      onShowFocusHighlight: (value) => setState(() => _isFocused = value),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap();
            return null;
          },
        ),
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: _isFocused
              ? Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                )
              : null,
        ),
        child: const SizedBox.square(dimension: _topRow),
      ),
    ),
  );
}

class _PointerPainter extends CustomPainter {
  const _PointerPainter(this.color, {required this.isDown});

  final Color color;
  final bool isDown;

  @override
  void paint(Canvas canvas, Size size) {
    final base = isDown ? 0.0 : size.height;
    final path = Path()
      ..moveTo(0, base)
      ..lineTo(size.width / 2, size.height - base)
      ..lineTo(size.width, base)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PointerPainter old) =>
      old.color != color || old.isDown != isDown;
}
