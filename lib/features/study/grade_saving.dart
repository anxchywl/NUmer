import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

// one write at a time, a refused one says why
mixin GradeSaving<T extends StatefulWidget> on State<T> {
  bool isSaving = false;

  // the way back is the caller's, it stays on the step when nothing was saved
  Future<bool> saveGrades(
    Future<GradeSaved> Function(GradesStore store, String uid, String semester)
    write, {
    required String failure,
  }) async {
    if (isSaving) return false;
    final l10n = AppLocalizations.of(context)!;
    setState(() => isSaving = true);
    final saved = await write(
      context.read<GradesStore>(),
      readGradesUid(context),
      semesterNameOn(l10n, DateTime.now()),
    );
    if (!mounted) return false;
    setState(() => isSaving = false);
    if (saved == GradeSaved.done) {
      NumerFeedback.play(NumerTouch.done);
      return true;
    }
    showAppMessage(
      context,
      saved == GradeSaved.stillSyncing ? l10n.gradesStillSyncing : failure,
      isError: true,
    );
    return false;
  }
}
