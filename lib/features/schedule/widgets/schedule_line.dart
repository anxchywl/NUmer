import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'class_texts.dart';

class ScheduleLine extends StatelessWidget {
  const ScheduleLine({
    super.key,
    required this.text,
    required this.onTap,
    this.color,
  });

  final String text;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final line = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: scheduleSide),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: context.text.itemStrong.copyWith(color: color),
          ),
        ),
      ),
    );
    return onTap == null ? line : NumerPressable(onTap: onTap, child: line);
  }
}

class ScheduleNote extends StatelessWidget {
  const ScheduleNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: scheduleSide,
      vertical: NumerSpace.xxxl * 2,
    ),
    child: Text(text, textAlign: TextAlign.center, style: context.text.heading),
  );
}
