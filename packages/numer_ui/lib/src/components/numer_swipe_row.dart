import 'dart:math';

import 'package:flutter/material.dart';
import '../tokens/numer_motion.dart';

// choices in one line, swiped sideways, that brings the chosen one into view
class NumerSwipeRow extends StatefulWidget {
  const NumerSwipeRow({
    super.key,
    required this.selected,
    required this.children,
    this.spacing = 0,
    this.side = 0,
    this.isCentred = false,
  });

  final int selected;
  final List<Widget> children;
  final double spacing;

  // the margin inside a row as wide as its sheet, without it the sheet has one
  final double side;

  // in the middle while all of them fit
  final bool isCentred;

  @override
  State<NumerSwipeRow> createState() => _NumerSwipeRowState();
}

class _NumerSwipeRowState extends State<NumerSwipeRow> {
  final _scroll = ScrollController();
  final _chosen = GlobalKey();

  @override
  void initState() {
    super.initState();
    _show(isAnimated: false);
  }

  @override
  void didUpdateWidget(NumerSwipeRow old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) _show(isAnimated: true);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _show({required bool isAnimated}) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final chosen = _chosen.currentContext?.findRenderObject();
        if (!mounted || chosen == null || !_scroll.hasClients) return;
        // only this row, the sheet around it stays where it is
        _scroll.position.ensureVisible(
          chosen,
          alignment: 0.5,
          duration: isAnimated
              ? NumerMotion.of(context, NumerMotion.slow)
              : Duration.zero,
          curve: NumerMotion.enter,
        );
      });

  @override
  Widget build(BuildContext context) => widget.isCentred
      ? LayoutBuilder(builder: (_, box) => _line(box.maxWidth))
      : _line(0);

  Widget _line(double room) => SingleChildScrollView(
    controller: _scroll,
    scrollDirection: Axis.horizontal,
    // runs on to the edges of the sheet
    clipBehavior: Clip.none,
    padding: EdgeInsets.symmetric(horizontal: widget.side),
    child: ConstrainedBox(
      constraints: BoxConstraints(minWidth: max(0, room - 2 * widget.side)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: widget.spacing,
        children: [
          for (final (index, child) in widget.children.indexed)
            KeyedSubtree(
              key: index == widget.selected ? _chosen : null,
              child: child,
            ),
        ],
      ),
    ),
  );
}
