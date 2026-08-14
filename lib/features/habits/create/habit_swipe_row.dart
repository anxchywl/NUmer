import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'habit_sheet_frame.dart';

// choices in one line, swiped sideways, that brings the chosen one into view
class HabitSwipeRow extends StatefulWidget {
  const HabitSwipeRow({
    super.key,
    required this.selected,
    required this.children,
    this.spacing = 0,
  });

  final int selected;
  final List<Widget> children;
  final double spacing;

  @override
  State<HabitSwipeRow> createState() => _HabitSwipeRowState();
}

class _HabitSwipeRowState extends State<HabitSwipeRow> {
  final _scroll = ScrollController();
  final _chosen = GlobalKey();

  @override
  void initState() {
    super.initState();
    _show(isAnimated: false);
  }

  @override
  void didUpdateWidget(HabitSwipeRow old) {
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
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: _scroll,
    scrollDirection: Axis.horizontal,
    // runs on to the edges of the sheet, which can be touched too
    padding: const EdgeInsets.symmetric(horizontal: habitSheetSide),
    child: Row(
      spacing: widget.spacing,
      children: [
        for (final (index, child) in widget.children.indexed)
          KeyedSubtree(
            key: index == widget.selected ? _chosen : null,
            child: child,
          ),
      ],
    ),
  );
}
