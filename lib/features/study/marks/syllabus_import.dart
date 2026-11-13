import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';

// says who reads the file before one is picked, then waits for the answer
class SyllabusImport extends StatefulWidget {
  const SyllabusImport({
    super.key,
    required this.uid,
    required this.onBack,
    required this.onRead,
    required this.onByHand,
  });

  final String uid;
  final VoidCallback onBack;
  final ValueChanged<List<WorkItem>> onRead;
  final VoidCallback onByHand;

  @override
  State<SyllabusImport> createState() => _SyllabusImportState();
}

class _SyllabusImportState extends State<SyllabusImport> {
  bool _isReading = false;
  SyllabusImportProblem? _problem;

  // leaving the step drops the answer
  Future<void> _read() async {
    if (_isReading) return;
    setState(() => _isReading = true);
    List<WorkItem>? work;
    SyllabusImportProblem? problem = _problem;
    try {
      work = await context.read<SyllabusReader>().read(widget.uid);
    } on SyllabusImportFailure catch (failure) {
      problem = failure.problem;
    }
    if (!mounted) return;
    setState(() {
      _isReading = false;
      _problem = problem;
    });
    if (work != null) widget.onRead(work);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final problem = _problem;
    // another file would be refused as well
    final isOver =
        problem == SyllabusImportProblem.rateLimited ||
        problem == SyllabusImportProblem.dailyLimit ||
        problem == SyllabusImportProblem.campusAccountRequired;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NumerSheetBar(title: l10n.syllabusTitle, onBack: widget.onBack),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: NumerSpace.xl),
          child: Semantics(
            liveRegion: problem != null,
            child: Text(
              problem == null ? l10n.syllabusNotice : _words(l10n, problem),
              textAlign: TextAlign.center,
              style: problem == null
                  ? context.text.item
                  : context.text.itemStrong,
            ),
          ),
        ),
        FilledButton(
          onPressed: isOver
              ? widget.onByHand
              : _isReading
              ? () {}
              : _read,
          child: isOver
              ? Text(l10n.workByHand)
              : NumerButtonChild(
                  label: _action(l10n, problem),
                  loading: _isReading,
                  loadingHint: l10n.loadingHint,
                ),
        ),
        if (problem != null && !isOver) ...[
          const SizedBox(height: NumerSpace.xs),
          Center(
            child: TextButton(
              onPressed: _isReading ? null : widget.onByHand,
              child: Text(l10n.workByHand),
            ),
          ),
        ],
      ],
    );
  }

  String _action(AppLocalizations l10n, SyllabusImportProblem? problem) =>
      switch (problem) {
        null => l10n.syllabusFile,
        SyllabusImportProblem.network ||
        SyllabusImportProblem.unavailable => l10n.retry,
        _ => l10n.syllabusOtherFile,
      };

  String _words(AppLocalizations l10n, SyllabusImportProblem problem) =>
      switch (problem) {
        SyllabusImportProblem.unsupportedType => l10n.syllabusWrongType,
        SyllabusImportProblem.tooLarge => l10n.syllabusTooLarge,
        SyllabusImportProblem.encrypted => l10n.syllabusLocked,
        SyllabusImportProblem.noText => l10n.syllabusNoText,
        SyllabusImportProblem.nothingFound => l10n.syllabusNothingFound,
        SyllabusImportProblem.rateLimited => l10n.syllabusLimit,
        SyllabusImportProblem.dailyLimit => l10n.syllabusDailyLimit,
        SyllabusImportProblem.campusAccountRequired => l10n.syllabusCampusOnly,
        SyllabusImportProblem.unavailable => l10n.syllabusUnavailable,
        SyllabusImportProblem.network => l10n.syllabusOffline,
      };
}
