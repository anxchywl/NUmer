import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';
import 'package:numer_app/shared/widgets/spring_in.dart';

// counts from one period to the next instead of jumping
class RollingTime extends StatelessWidget {
  const RollingTime({super.key, required this.seconds, required this.style});

  final int seconds;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SpringIn(
      value: seconds.toDouble(),
      from: seconds.toDouble(),
      builder: (context, shown) => Text(
        formatDuration(l10n, math.max(0, shown.round())),
        maxLines: 1,
        style: style,
      ),
    );
  }
}
