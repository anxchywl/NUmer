import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';

const _dotSize = 12.0;

class SessionRow extends StatelessWidget {
  const SessionRow({
    super.key,
    required this.title,
    required this.details,
    required this.seconds,
    required this.onTap,
    this.color,
  });

  final String title;

  // when it was, with the note after it
  final List<String> details;
  final int seconds;
  final VoidCallback? onTap;

  // the course dot, null leaves no room for one
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = this.color;
    final when = details.where((part) => part.isNotEmpty).join(', ');
    final time = formatDuration(l10n, seconds);
    return NumerPressable(
      onTap: onTap,
      semanticLabel: [title, when, time].join(', '),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (color != null) ...[
              Container(
                width: _dotSize,
                // the middle of the first line, at any text size
                height: MediaQuery.textScalerOf(context).scale(20),
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: NumerSpace.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.itemStrong),
                  const SizedBox(height: 2),
                  Text(
                    when,
                    style: context.text.label.copyWith(
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: NumerSpace.md),
            Text(time, style: context.text.itemStrong),
          ],
        ),
      ),
    );
  }
}
