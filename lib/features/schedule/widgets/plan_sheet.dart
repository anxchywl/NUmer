import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/word_line.dart';

import '../data/class_timetable.dart';
import 'class_texts.dart';

const _nameId = 'name';
const _nameLimit = 24;

typedef PlanAnswer = ({ClassTerm term, String name, bool isDeleted});

// names a schedule, a new one also gets its semester here
Future<PlanAnswer?> showPlanSheet(
  BuildContext context, {
  required List<ClassTerm> terms,
  required ClassTerm term,
  required String name,
  required String Function(ClassTerm term) hintOf,
  bool isNew = false,
  bool canDelete = false,
}) => showNumerFormSheet<PlanAnswer>(
  context,
  builder: (_) => PlanSheet(
    terms: terms,
    term: term,
    name: name,
    hintOf: hintOf,
    isNew: isNew,
    canDelete: canDelete,
  ),
);

class PlanSheet extends StatefulWidget {
  const PlanSheet({
    super.key,
    required this.terms,
    required this.term,
    required this.name,
    required this.hintOf,
    required this.isNew,
    required this.canDelete,
  });

  final List<ClassTerm> terms;
  final ClassTerm term;
  final String name;

  // what it is called without a name of its own
  final String Function(ClassTerm term) hintOf;
  final bool isNew;
  final bool canDelete;

  @override
  State<PlanSheet> createState() => _PlanSheetState();
}

class _PlanSheetState extends State<PlanSheet> {
  final _focus = NumerSheetFocusMode();
  late final _name = TextEditingController(text: widget.name);
  late ClassTerm _term = widget.term;

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _close({bool isDeleted = false}) => Navigator.of(
    context,
  ).pop((term: _term, name: _name.text.trim(), isDeleted: isDeleted));

  Future<void> _delete(AppLocalizations l10n) async {
    _focus.release();
    final confirmed = await showNumerConfirm(
      context,
      title: l10n.scheduleDeletePlan(
        widget.name.isEmpty ? widget.hintOf(_term) : widget.name,
      ),
      confirmLabel: l10n.delete,
      destructive: true,
      closesSheet: true,
    );
    if (mounted && confirmed) _close(isDeleted: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return NumerSheetFrame(
      child: NumerFocusForm(
        focus: _focus,
        doneLabel: l10n.focusDone,
        bar: Padding(
          padding: const EdgeInsets.only(bottom: NumerSpace.md),
          child: NumerSheetBar(
            title: widget.isNew
                ? l10n.scheduleAddPlan
                : l10n.moduleScheduleTitle,
            hasBack: false,
            leading: widget.canDelete
                ? NumerSheetBarAction(
                    icon: Icons.delete_outline_rounded,
                    tooltip: l10n.delete,
                    isDestructive: true,
                    onPressed: () => _delete(l10n),
                  )
                : null,
            actions: [
              NumerSheetBarAction(
                icon: Icons.check_rounded,
                tooltip: l10n.save,
                onPressed: _close,
              ),
            ],
          ),
        ),
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NumerFormField(
              label: l10n.workName,
              controller: _name,
              focusNode: _focus.nodeFor(_nameId),
              isOnSheet: true,
              hint: widget.hintOf(_term),
              formatters: [LengthLimitingTextInputFormatter(_nameLimit)],
              maxLength: _nameLimit,
              capitalization: TextCapitalization.sentences,
            ),
            if (widget.isNew && widget.terms.length > 1)
              NumerFocusFold(
                hidden: _focus.hidesChrome,
                animateSize: false,
                child: _semesters(l10n),
              ),
          ],
        ),
      ),
    );
  }

  Widget _semesters(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: NumerSpace.lg),
      NumerFormLabel(l10n.homeGpaSemester),
      WordLine(
        values: widget.terms,
        labelOf: (term) => semesterText(l10n, term, short: true),
        selected: _term,
        onSelect: (term) => setState(() => _term = term),
      ),
    ],
  );
}
