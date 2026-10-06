import 'package:flutter/material.dart';

import '../tokens/numer_motion.dart';

// keeps the place of a control that comes and goes, so its neighbours stay put
class NumerPresence extends StatelessWidget {
  const NumerPresence({super.key, required this.isShown, required this.child});

  final bool isShown;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !isShown,
    child: ExcludeFocus(
      excluding: !isShown,
      child: ExcludeSemantics(
        excluding: !isShown,
        child: AnimatedOpacity(
          duration: NumerMotion.of(context, NumerMotion.slow),
          curve: NumerMotion.enter,
          opacity: isShown ? 1 : 0,
          child: child,
        ),
      ),
    ),
  );
}
