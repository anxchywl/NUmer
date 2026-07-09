import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import 'grade_parts.dart';
import 'grades_overview.dart';
import 'grades_store.dart';

String semesterTitle(AppLocalizations l10n, SemesterResult semester) =>
    semester.name.isEmpty ? l10n.homeGpaSemester : semester.name;

Future<void> showCurrentSemesterSheet(
  BuildContext context, {
  required String uid,
  required GradesOverview overview,
}) async {
  final store = context.read<GradesStore>();
  final l10n = AppLocalizations.of(context)!;
  final picked = await showNumerSheet<String>(
    context,
    title: l10n.gpaCurrentSemester,
    builder: (context) => Padding(
      padding: const EdgeInsets.only(bottom: NumerSpace.lg),
      child: Column(
        children: [
          for (final semester in overview.semesters)
            _SemesterChoice(
              title: semesterTitle(l10n, semester),
              isChosen: semester.id == overview.current?.id,
              onTap: () => Navigator.pop(context, semester.id),
            ),
        ],
      ),
    ),
  );
  if (picked == null) return;
  // the semester that is current anyway stays open to the next one
  final isAutomatic = picked == overview.automatic?.id;
  await store.setCurrentSemester(uid, isAutomatic ? null : picked);
}

class _SemesterChoice extends StatelessWidget {
  const _SemesterChoice({
    required this.title,
    required this.isChosen,
    required this.onTap,
  });

  final String title;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NumerPressable(
    selected: isChosen,
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: gradesTarget),
      child: Row(
        spacing: NumerSpace.md,
        children: [
          Expanded(child: Text(title, style: context.text.rowTitle)),
          if (isChosen)
            Icon(Icons.check, color: Theme.of(context).colorScheme.primary),
        ],
      ),
    ),
  );
}
