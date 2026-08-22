import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/underlined_field.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/figure_text.dart';

import '../data/study_session.dart';
import '../session_dates.dart';

const _maxNote = 160;

typedef _Outcome = ({String? note, bool delete});

// the note of a session and the way to delete it, both saved from here
Future<void> showSessionSheet(
  BuildContext context,
  StudySession session, {
  required String courseName,
}) async {
  final state = context.read<AppState>();
  final l10n = AppLocalizations.of(context)!;
  // the row that was tapped is gone once its session is
  final host = Navigator.of(context, rootNavigator: true).context;
  final outcome = await showNumerFormSheet<_Outcome>(
    context,
    builder: (_) => SessionSheet(
      session: session,
      courseName: courseName,
      hasNote: state.quickNotesEnabled,
    ),
  );
  if (outcome == null || !host.mounted) return;
  if (outcome.delete) return _delete(host, state, session);
  final note = outcome.note?.trim();
  if (note == null || note == session.note) return;
  await state.saveSessionNotes(id: session.id, notes: note);
  if (host.mounted) showAppMessage(host, l10n.notesSaved);
}

Future<void> _delete(
  BuildContext context,
  AppState state,
  StudySession session,
) async {
  await state.deleteSession(
    id: session.id,
    courseId: session.courseId,
    startLocal: session.start,
    endLocal: session.end,
  );
  if (!context.mounted) return;
  showAppMessage(context, AppLocalizations.of(context)!.sessionDeleted);
}

class SessionSheet extends StatefulWidget {
  const SessionSheet({
    super.key,
    required this.session,
    required this.courseName,
    required this.hasNote,
  });

  final StudySession session;
  final String courseName;

  // off with the quick notes setting
  final bool hasNote;

  @override
  State<SessionSheet> createState() => _SessionSheetState();
}

class _SessionSheetState extends State<SessionSheet> {
  final _focus = NumerSheetFocusMode();
  late final _note = TextEditingController(text: widget.session.note);

  @override
  void dispose() {
    _note.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _close({bool delete = false}) => Navigator.pop<_Outcome>(context, (
    note: widget.hasNote && !delete ? _note.text : null,
    delete: delete,
  ));

  Future<void> _askToDelete() async {
    final l10n = AppLocalizations.of(context)!;
    final isConfirmed = await showNumerConfirm(
      context,
      title: l10n.deleteSession,
      body: l10n.deleteSessionMessage,
      confirmLabel: l10n.delete,
      destructive: true,
      closesSheet: true,
    );
    if (isConfirmed && mounted) _close(delete: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // the focus mode does not tell when only the keyboard moves
    MediaQuery.viewInsetsOf(context);
    return NumerSheetBody(
      title: widget.hasNote ? l10n.sessionNoteTitle : l10n.sessionTitle,
      focusMode: _focus,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NumerFocusFold(hidden: _focus.hidesChrome, child: _summary(context)),
          if (widget.hasNote) _field(context),
        ],
      ),
      primaryAction: ListenableBuilder(
        listenable: _focus,
        builder: (context, _) => _actions(context),
      ),
    );
  }

  Widget _summary(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final session = widget.session;
    return Column(
      children: [
        FigureText(
          parts: durationParts(l10n, session.seconds),
          numberStyle: context.text.figureLarge,
          unitStyle: context.text.figureSmall,
          alignment: Alignment.center,
        ),
        const SizedBox(height: NumerSpace.sm),
        Text(
          widget.courseName,
          textAlign: TextAlign.center,
          style: context.text.itemStrong,
        ),
        const SizedBox(height: 2),
        Text(
          '${dayName(l10n, session.day)}, ${l10n.sessionSpan(clockTime(l10n, session.start), clockTime(l10n, session.end))}',
          textAlign: TextAlign.center,
          style: context.text.label.copyWith(fontWeight: FontWeight.w400),
        ),
        const SizedBox(height: NumerSpace.xl),
      ],
    );
  }

  Widget _field(BuildContext context) => TextField(
    controller: _note,
    focusNode: _focus.nodeFor('note'),
    decoration: underlinedField(
      context,
      hint: AppLocalizations.of(context)!.sessionNotesHint,
    ),
    minLines: 1,
    maxLines: 4,
    textCapitalization: TextCapitalization.sentences,
    inputFormatters: [
      LengthLimitingTextInputFormatter(_maxNote),
      FilteringTextInputFormatter.allow(
        RegExp(r'[\p{L}\p{N} ,.]', unicode: true),
      ),
    ],
  );

  Widget _actions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FilledButton(onPressed: _close, child: Text(l10n.focusDone)),
        NumerFocusFold(
          hidden: _focus.hidesChrome,
          child: Padding(
            padding: const EdgeInsets.only(top: NumerSpace.sm),
            child: TextButton(
              style: NumerTheme.destructive(Theme.of(context).colorScheme),
              onPressed: _askToDelete,
              child: Text(l10n.sessionDeleteAction),
            ),
          ),
        ),
      ],
    );
  }
}
