import 'package:flutter/material.dart';

import '../tokens/numer_motion.dart';

// one part of a page leaves before the next one comes, instead of a jump
class NumerSliverSwap extends StatefulWidget {
  const NumerSliverSwap({super.key, required this.shown, required this.sliver});

  // names what the sliver is, a new name starts the change
  final Object shown;
  final Widget sliver;

  @override
  State<NumerSliverSwap> createState() => _NumerSliverSwapState();
}

class _NumerSliverSwapState extends State<NumerSliverSwap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _opacity = AnimationController(
    vsync: this,
    value: 1,
    duration: NumerMotion.base,
    reverseDuration: NumerMotion.fast,
  )..addStatusListener(_onStatus);
  late NumerSliverSwap _current = widget;

  @override
  void didUpdateWidget(NumerSliverSwap old) {
    super.didUpdateWidget(old);
    if (widget.shown == _current.shown ||
        MediaQuery.disableAnimationsOf(context)) {
      _current = widget;
      _opacity.forward();
    } else {
      _opacity.reverse();
    }
  }

  @override
  void dispose() {
    _opacity.dispose();
    super.dispose();
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.dismissed) return;
    setState(() => _current = widget);
    _opacity.forward();
  }

  @override
  Widget build(BuildContext context) =>
      SliverFadeTransition(opacity: _opacity, sliver: _current.sliver);
}
