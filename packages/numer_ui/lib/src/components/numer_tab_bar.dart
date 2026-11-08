import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../feedback/numer_feedback.dart';
import '../tokens/numer_motion.dart';
import '../tokens/numer_space.dart';
import '../tokens/numer_text.dart';
import '../tokens/numer_tile_text.dart';
import 'numer_pressable.dart';

const double _blurSigma = 22;
const double _iconSize = 24;
const double _maxTextScale = 1.15;

// the tallest strip that holds only a gesture handle, system buttons need more
const double _maxGestureInset = 34;

class NumerTabItem {
  const NumerTabItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

// the one translucent surface, it floats over the page on both platforms
class NumerTabBar extends StatelessWidget {
  const NumerTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  static const double height = 64;

  final List<NumerTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static double bottomOf(BuildContext context) {
    final inset = MediaQuery.viewPaddingOf(context).bottom;
    if (inset == 0) return NumerSpace.lg;
    return inset <= _maxGestureInset ? NumerSpace.xl : inset + NumerSpace.sm;
  }

  // from the bottom of the screen to the top edge of the bar
  static double topOf(BuildContext context) => bottomOf(context) + height;

  // the room around the bar, all of it inside the widget
  static EdgeInsets marginOf(BuildContext context) {
    final sides = MediaQuery.viewPaddingOf(context);
    return EdgeInsets.only(
      left: sides.left + NumerSpace.lg,
      right: sides.right + NumerSpace.lg,
      bottom: bottomOf(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(height / 2);

    return Padding(
      padding: marginOf(context),
      child: RepaintBoundary(
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: _blurSigma, sigmaY: _blurSigma),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surface.withValues(alpha: isDark ? 0.64 : 0.7),
                borderRadius: radius,
                border: Border.all(
                  color: scheme.onSurface.withValues(alpha: 0.08),
                ),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: SizedBox(height: height, child: _slots()),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _slots() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NumerSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, item) in items.indexed)
            Expanded(
              child: NumerPressable(
                touch: NumerTouch.tab,
                semanticLabel: item.label,
                selected: index == currentIndex,
                onTap: () => onTap(index),
                child: NumerTabSlot(
                  item: item,
                  selected: index == currentIndex,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// one tab of the bar, also outside it where the bar is arranged
class NumerTabSlot extends StatelessWidget {
  const NumerTabSlot({super.key, required this.item, required this.selected});

  final NumerTabItem item;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: selected ? 1 : 0),
      duration: NumerMotion.of(context, NumerMotion.base),
      curve: NumerMotion.enter,
      builder: (context, t, _) {
        final color = Color.lerp(scheme.onSurfaceVariant, scheme.primary, t);
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              children: [
                if (t < 1) _icon(item.icon, color, 1 - t),
                if (t > 0) _icon(item.selectedIcon, color, t),
              ],
            ),
            const SizedBox(height: 2),
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: _maxTextScale,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                // keeps two long labels apart on a narrow screen
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: context.text.micro.copyWith(color: color),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _icon(IconData icon, Color? color, double opacity) => FadeTransition(
    opacity: AlwaysStoppedAnimation(opacity),
    child: Icon(icon, size: _iconSize, color: color),
  );
}
