import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import '../../nudge/tab_presence.dart';

const _breath = Duration(milliseconds: 1400);
const _dimmest = 0.55;
const _line = 2.5;

// the green light around a circle, it breathes only while it can be seen
class StudyingLight extends StatefulWidget {
  const StudyingLight({super.key});

  @override
  State<StudyingLight> createState() => _StudyingLightState();
}

class _StudyingLightState extends State<StudyingLight>
    with SingleTickerProviderStateMixin, TabPresence {
  late final _dim = AnimationController(vsync: this, duration: _breath);
  late final _opacity = Tween<double>(
    begin: 1,
    end: _dimmest,
  ).animate(CurvedAnimation(parent: _dim, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    onPresenceChanged();
  }

  @override
  void onPresenceChanged() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _dim.value = 0;
    } else if (!isPresent) {
      _dim.stop();
    } else if (!_dim.isAnimating) {
      _dim.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _dim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final live = Theme.of(context).extension<NumerColors>()!.live;
    return RepaintBoundary(
      child: FadeTransition(
        opacity: _opacity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: live,
              width: _line,
              strokeAlign: BorderSide.strokeAlignOutside,
            ),
            boxShadow: NumerShadow.halo(live),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
