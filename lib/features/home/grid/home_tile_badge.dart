import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const _circle = 24.0;
const _target = 48.0;

// the round minus on the corner of a tile while home is edited
class HomeTileBadge extends StatefulWidget {
  const HomeTileBadge({super.key, required this.isShown, required this.onTap});

  final bool isShown;
  final VoidCallback onTap;

  @override
  State<HomeTileBadge> createState() => _HomeTileBadgeState();
}

class _HomeTileBadgeState extends State<HomeTileBadge>
    with SingleTickerProviderStateMixin {
  late final _shown = AnimationController.unbounded(
    vsync: this,
    value: widget.isShown ? 1 : 0,
  );

  @override
  void didUpdateWidget(HomeTileBadge old) {
    super.didUpdateWidget(old);
    if (old.isShown == widget.isShown) return;
    _shown.springTo(
      widget.isShown ? 1 : 0,
      widget.isShown ? NumerSpring.pop : NumerSpring.exit,
      velocity: _shown.velocity,
    );
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _shown,
      builder: (context, child) {
        final shown = _shown.value;
        if (shown <= 0 && !widget.isShown) return const SizedBox.shrink();
        return FadeTransition(
          opacity: AlwaysStoppedAnimation(shown.clamp(0.0, 1.0)),
          child: Transform.scale(
            scale: reduced ? 1 : shown,
            alignment: const Alignment(-0.5, -0.5),
            child: child,
          ),
        );
      },
      // the tile already offers removing as an action of its own
      child: ExcludeSemantics(
        child: IgnorePointer(
          ignoring: !widget.isShown,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: const SizedBox.square(
              dimension: _target,
              child: Align(alignment: Alignment.topLeft, child: _Minus()),
            ),
          ),
        ),
      ),
    );
  }
}

class _Minus extends StatelessWidget {
  const _Minus();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: AppLocalizations.of(context)!.homeWidgetRemove,
      child: Container(
        width: _circle,
        height: _circle,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          shape: BoxShape.circle,
        ),
        child: Container(
          width: 10,
          height: 2,
          decoration: BoxDecoration(
            color: scheme.onSurface,
            borderRadius: BorderRadius.circular(NumerRadius.full),
          ),
        ),
      ),
    );
  }
}
