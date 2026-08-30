import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'work_format.dart';

const _height = 60.0;

// one assignment, a tap marks or changes it
class WorkRow extends StatelessWidget {
  const WorkRow({
    super.key,
    required this.item,
    required this.onTap,
    this.showsScore = true,
  });

  final WorkItem item;
  final VoidCallback onTap;

  // while the list is put together there is nothing to mark yet
  final bool showsScore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final weight = l10n.workPercent(formatAmount(l10n, item.weight));
    final score = item.score;
    return NumerPressable(
      onTap: onTap,
      style: NumerPressStyle.tile,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _height),
        child: Row(
          spacing: NumerSpace.md,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.itemStrong,
                  ),
                  if (showsScore)
                    Text(
                      weight,
                      style: context.text.label.copyWith(
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
            ),
            Text(
              switch (score) {
                _ when !showsScore => weight,
                null => l10n.add,
                final score =>
                  '${formatAmount(l10n, score)}/'
                      '${formatAmount(l10n, item.maximum)}',
              },
              style: context.text.itemStrong.copyWith(
                color: showsScore && score == null ? colors.primary : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// the last row, with the weight that is still free
class AddWorkRow extends StatelessWidget {
  const AddWorkRow({super.key, required this.onTap, this.free = 0});

  final VoidCallback onTap;
  final double free;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return NumerPressable(
      onTap: onTap,
      style: NumerPressStyle.tile,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _height),
        child: Row(
          spacing: NumerSpace.md,
          children: [
            Expanded(
              child: Text(
                l10n.workAdd,
                style: context.text.itemStrong.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            if (free > 0)
              Text(
                l10n.workFree(formatAmount(l10n, free)),
                style: context.text.label.copyWith(fontWeight: FontWeight.w400),
              ),
          ],
        ),
      ),
    );
  }
}
