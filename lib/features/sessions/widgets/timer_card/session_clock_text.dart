import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import '../../models/session_clock.dart';

const double _pausedOpacity = 0.45;

// the big time of the card with one line under it
class SessionClockText extends StatelessWidget {
  const SessionClockText({
    super.key,
    required this.seconds,
    required this.caption,
    this.isPaused = false,
  });

  final int seconds;
  final String caption;
  final bool isPaused;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      AnimatedOpacity(
        duration: NumerMotion.slow,
        opacity: isPaused ? _pausedOpacity : 1,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(clockText(seconds), style: context.text.clock),
        ),
      ),
      Text(
        caption,
        textAlign: TextAlign.center,
        style: context.text.label.copyWith(fontWeight: FontWeight.w400),
      ),
    ],
  );
}
