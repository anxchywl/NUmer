import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'news_face_data.dart';

const double _step = 6;
const double _sideStep = 8;
const _maximumEdges = 2;

const double _leavingDrop = 16;
const double _leavingScale = 0.94;

// the first item on top, the edges of the next ones under it
class NewsCardStack extends StatefulWidget {
  const NewsCardStack({
    super.key,
    required this.items,
    required this.radius,
    required this.cardBuilder,
  });

  final List<NewsFaceItem> items;
  final double radius;
  final Widget Function(NewsFaceItem item) cardBuilder;

  @override
  State<NewsCardStack> createState() => _NewsCardStackState();
}

class _NewsCardStackState extends State<NewsCardStack>
    with SingleTickerProviderStateMixin {
  // from 0 to 1 while the next card takes the place of the one before
  late final _advance = AnimationController.unbounded(vsync: this, value: 1);
  NewsFaceItem? _leaving;

  @override
  void didUpdateWidget(NewsCardStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.items.first;
    if (widget.items.any((item) => item.id == before.id)) return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    _leaving = before;
    _advance
      ..value = 0
      ..springTo(1, NumerSpring.reflow).whenComplete(() {
        if (mounted) setState(() => _leaving = null);
      });
  }

  @override
  void dispose() {
    _advance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final edges = (widget.items.length - 1).clamp(0, _maximumEdges);
    final fills = [
      scheme.surface,
      scheme.surfaceContainer,
      scheme.surfaceContainerHigh,
    ];
    final leaving = _leaving;
    return LayoutBuilder(
      builder: (context, box) => AnimatedBuilder(
        animation: _advance,
        builder: (context, _) {
          final t = _advance.value.clamp(0.0, 1.0);
          final height = box.maxHeight - _step * edges;
          return Stack(
            children: [
              for (var depth = edges; depth > 0; depth--)
                _place(depth.toDouble(), height, _fill(fills[depth])),
              _place(
                1 - t,
                height,
                _fill(
                  Color.lerp(fills[1], fills[0], t)!,
                  widget.cardBuilder(widget.items.first),
                ),
              ),
              if (leaving != null)
                _place(0, height, _leavingCard(leaving, t, fills[0])),
            ],
          );
        },
      ),
    );
  }

  Widget _place(double depth, double height, Widget child) => Positioned(
    left: _sideStep * depth,
    right: _sideStep * depth,
    top: _step * depth,
    height: height,
    child: child,
  );

  Widget _fill(Color color, [Widget? child]) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(widget.radius),
    ),
    child: child,
  );

  Widget _leavingCard(NewsFaceItem item, double t, Color fill) => IgnorePointer(
    child: ExcludeSemantics(
      child: FadeTransition(
        opacity: AlwaysStoppedAnimation((1 - 2 * t).clamp(0, 1)),
        child: Transform.translate(
          offset: Offset(0, _leavingDrop * t),
          child: Transform.scale(
            scale: 1 - (1 - _leavingScale) * t,
            alignment: Alignment.bottomCenter,
            child: _fill(fill, widget.cardBuilder(item)),
          ),
        ),
      ),
    ),
  );
}
