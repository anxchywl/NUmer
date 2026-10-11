import 'package:flutter/material.dart';

import '../tokens/numer_radius.dart';

// the short line under a chosen word
class NumerChoiceMark extends StatelessWidget {
  const NumerChoiceMark({super.key, this.color});

  // the accent unless what is chosen has its own
  final Color? color;

  static const width = 24.0;
  static const height = 3.0;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color ?? Theme.of(context).colorScheme.primary,
      borderRadius: BorderRadius.circular(NumerRadius.full),
    ),
    child: const SizedBox(width: width, height: height),
  );
}
