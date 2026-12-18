import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

// says whether the page shows the week or builds one
class ScheduleTitle extends StatelessWidget {
  const ScheduleTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: NumerMotion.of(context, NumerMotion.slow),
    layoutBuilder: (current, previous) => Stack(
      alignment: Alignment.centerLeft,
      children: [...previous, ?current],
    ),
    child: NumerFittedTitle(text, key: ValueKey(text)),
  );
}
