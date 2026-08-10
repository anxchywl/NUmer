import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/numer_text.dart';
import '../tokens/numer_tile_text.dart';
import '../tokens/numer_motion.dart';
import 'numer_icon_action.dart';

const double _avatarSize = 32;
const int _maxActions = 2;

const double _sidePadding = 18;
// the avatar sits in the middle of its 48 target, so its edge lands on the padding
const double _actionsRight = 10;
const double _rowHeight = 48;
const double _collapsedHeight = 56;
const double _expandedHeight = 68;
const double _collapseDistance = 32;
const double _collapsedTitleScale = 17 / 24;
const double _maxTextScale = 1.3;

class NumerShellHeader extends StatelessWidget {
  const NumerShellHeader({
    super.key,
    required this.title,
    this.actions = const [],
    required this.avatar,
    required this.avatarTooltip,
    required this.onAvatarPressed,
    this.editing,
  });

  final Widget title;
  final List<Widget> actions;
  final Widget avatar;
  final String avatarTooltip;
  final VoidCallback onAvatarPressed;

  // stands in for the actions and the avatar while the page is edited
  final Widget? editing;

  @override
  Widget build(BuildContext context) {
    assert(actions.length <= _maxActions, 'at most two actions');

    return SliverPersistentHeader(
      pinned: true,
      delegate: _HeaderDelegate(
        top: _rowTop(MediaQuery.paddingOf(context).top),
        title: title,
        trailing: AnimatedSwitcher(
          duration: NumerMotion.of(context, NumerMotion.fast),
          child: KeyedSubtree(
            key: ValueKey(editing != null),
            child: editing ?? _actions(),
          ),
        ),
      ),
    );
  }

  Widget _actions() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ...actions,
      NumerIconAction(
        tooltip: avatarTooltip,
        onPressed: onAvatarPressed,
        icon: SizedBox.square(dimension: _avatarSize, child: avatar),
      ),
    ],
  );

  // a tall status bar is empty at its foot, so the row may reach up to 11 into it
  static double _rowTop(double safeTop) =>
      safeTop - (safeTop - 36).clamp(0.0, 11.0);
}

class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  const _HeaderDelegate({
    required this.top,
    required this.title,
    required this.trailing,
  });

  final double top;
  final Widget title;
  final Widget trailing;

  @override
  double get minExtent => top + _collapsedHeight;

  @override
  double get maxExtent => top + _expandedHeight;

  @override
  bool shouldRebuild(_HeaderDelegate oldDelegate) => true;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool _) {
    final scheme = Theme.of(context).colorScheme;
    final progress = (shrinkOffset / _collapseDistance).clamp(0.0, 1.0);
    final line = ((progress - 0.85) / 0.15).clamp(0.0, 1.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle(scheme.brightness),
      child: Material(
        color: scheme.surface,
        child: Stack(
          children: [
            Positioned(
              left: _sidePadding,
              right: _actionsRight,
              top: top,
              height: _rowHeight,
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: _maxTextScale,
                child: Row(
                  children: [
                    Expanded(
                      child: _Title(progress: progress, child: title),
                    ),
                    trailing,
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 1,
              child: ColoredBox(
                color: scheme.outlineVariant.withValues(alpha: line),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // only the status bar, the navigation bar keeps what the app set
  static SystemUiOverlayStyle _overlayStyle(Brightness brightness) {
    final style = brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: style.statusBarBrightness,
      statusBarIconBrightness: style.statusBarIconBrightness,
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: 1 - (1 - _collapsedTitleScale) * progress,
      alignment: Alignment.centerLeft,
      child: LayoutBuilder(
        builder: (context, constraints) => Align(
          alignment: Alignment.centerLeft,
          // a long title shrinks before it is cut
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: math.max(0, constraints.maxWidth / 0.7),
              ),
              child: Semantics(
                header: true,
                child: DefaultTextStyle(
                  style: context.text.pageTitle,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
