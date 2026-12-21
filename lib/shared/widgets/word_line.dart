import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

// any number of words in one line to swipe, the chosen one comes to the middle
class WordLine<T> extends StatefulWidget {
  const WordLine({
    super.key,
    required this.values,
    required this.labelOf,
    required this.selected,
    required this.onSelect,
    this.onHold,
    this.trailing,
    this.sideInset = 0,
  });

  final List<T> values;
  final String Function(T) labelOf;
  final T? selected;
  final ValueChanged<T> onSelect;
  final ValueChanged<T>? onHold;
  final Widget? trailing;
  final double sideInset;

  @override
  State<WordLine<T>> createState() => _WordLineState<T>();
}

class _WordLineState<T> extends State<WordLine<T>> {
  final _chosen = GlobalKey();

  @override
  void initState() {
    super.initState();
    // the remembered one may stand beyond the edge
    WidgetsBinding.instance.addPostFrameCallback((_) => _show(Duration.zero));
  }

  @override
  void didUpdateWidget(WordLine<T> old) {
    super.didUpdateWidget(old);
    if (old.selected == widget.selected &&
        old.values.length == widget.values.length) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _show(NumerMotion.of(context, NumerMotion.slow));
    });
  }

  void _show(Duration duration) {
    final chosen = _chosen.currentContext;
    if (chosen == null) return;
    // only this line moves, not the page around it
    Scrollable.of(chosen, axis: Axis.horizontal).position.ensureVisible(
      chosen.findRenderObject()!,
      alignment: 0.5,
      duration: duration,
      curve: NumerMotion.enter,
    );
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.symmetric(horizontal: widget.sideInset),
    child: Row(
      spacing: NumerSpace.sm,
      children: [
        for (final value in widget.values)
          GestureDetector(
            key: value == widget.selected ? _chosen : null,
            onLongPress: widget.onHold == null
                ? null
                : () => widget.onHold!(value),
            child: NumerWordChoice(
              label: widget.labelOf(value),
              isSelected: value == widget.selected,
              onTap: () => widget.onSelect(value),
            ),
          ),
        ?widget.trailing,
      ],
    ),
  );
}
