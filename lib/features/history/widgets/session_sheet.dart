import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/figure_text.dart';
import 'package:numer_app/shared/widgets/sheet_frame.dart';

import '../data/study_session.dart';
import '../session_dates.dart';

// what a session was and the way to delete it
Future<void> showSessionSheet(
  BuildContext context,
  StudySession session, {
  required String courseName,
}) async {
  final state = context.read<AppState>();
  // the row that was tapped is gone once its session is
  final host = Navigator.of(context, rootNavigator: true).context;
  final isDeleted = await showNumerFormSheet<bool>(
    context,
    builder: (_) => SessionSheet(session: session, courseName: courseName),
  );
  if (isDeleted != true || !host.mounted) return;
  await state.deleteSession(
    id: session.id,
    courseId: session.courseId,
    startLocal: session.start,
    endLocal: session.end,
  );
  if (!host.mounted) return;
  showAppMessage(host, AppLocalizations.of(host)!.sessionDeleted);
}

class SessionSheet extends StatelessWidget {
  const SessionSheet({
    super.key,
    required this.session,
    required this.courseName,
  });

  final StudySession session;
  final String courseName;

  Future<void> _askToDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final isConfirmed = await showNumerConfirm(
      context,
      title: l10n.deleteSession,
      body: l10n.deleteSessionMessage,
      confirmLabel: l10n.delete,
      destructive: true,
      closesSheet: true,
    );
    if (isConfirmed && context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final span = l10n.sessionSpan(
      clockTime(l10n, session.start),
      clockTime(l10n, session.end),
    );
    return SheetFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FigureText(
            parts: durationParts(l10n, session.seconds),
            numberStyle: context.text.figureLarge,
            unitStyle: context.text.figureSmall,
            alignment: Alignment.center,
          ),
          const SizedBox(height: NumerSpace.sm),
          Text(
            courseName,
            textAlign: TextAlign.center,
            style: context.text.itemStrong,
          ),
          const SizedBox(height: 2),
          Text(
            '${dayName(l10n, session.day)}, $span',
            textAlign: TextAlign.center,
            style: context.text.label.copyWith(fontWeight: FontWeight.w400),
          ),
          const SizedBox(height: NumerSpace.xl),
          TextButton(
            style: NumerTheme.destructive(Theme.of(context).colorScheme),
            onPressed: () => _askToDelete(context),
            child: Text(l10n.sessionDeleteAction),
          ),
        ],
      ),
    );
  }
}
