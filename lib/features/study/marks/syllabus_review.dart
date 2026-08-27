import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/sheet_bar.dart';

import 'work_format.dart';
import 'work_row.dart';

// what was read from a file, nothing is saved before the check
class SyllabusReview extends StatelessWidget {
  const SyllabusReview({
    super.key,
    required this.work,
    required this.isSaving,
    required this.onBack,
    required this.onOpen,
    required this.onAdd,
    required this.onSave,
  });

  final List<WorkItem> work;
  final bool isSaving;
  final VoidCallback onBack;
  final ValueChanged<WorkItem> onOpen;
  final VoidCallback onAdd;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = totalWeight(work);
    final isOver = total > fullWeight;
    final canSave = work.isNotEmpty && !isOver && !isSaving;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetBar(
          title: l10n.workTitle,
          onBack: isSaving ? null : onBack,
          actions: [
            SheetBarAction(
              icon: Icons.check_rounded,
              tooltip: l10n.save,
              onPressed: canSave ? onSave : null,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: NumerSpace.sm),
          child: Semantics(
            liveRegion: isOver,
            child: Text(
              work.isEmpty
                  ? l10n.studyNothingYet
                  : l10n.workTotal(formatAmount(l10n, total)),
              textAlign: TextAlign.center,
              style: context.text.itemStrong.copyWith(
                color: isOver ? Theme.of(context).colorScheme.error : null,
              ),
            ),
          ),
        ),
        for (final item in work)
          WorkRow(
            key: ValueKey(item.id),
            item: item,
            showsScore: false,
            onTap: () => onOpen(item),
          ),
        AddWorkRow(onTap: onAdd),
      ],
    );
  }
}
