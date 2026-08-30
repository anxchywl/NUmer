import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/focus_form.dart';
import 'package:numer_app/shared/widgets/sheet_bar.dart';
import 'package:numer_app/shared/widgets/underlined_field.dart';

import 'work_format.dart';

const _longestName = 80;

// the name and the weight of one assignment
class WorkForm extends StatefulWidget {
  const WorkForm({
    super.key,
    required this.item,
    required this.others,
    required this.isSaving,
    required this.onBack,
    required this.onSave,
    required this.onDelete,
    this.mayExceed = false,
  });

  // null for a new one
  final WorkItem? item;
  final List<WorkItem> others;
  final bool isSaving;
  final VoidCallback onBack;
  final ValueChanged<WorkItem> onSave;

  // null for a new one
  final VoidCallback? onDelete;

  // a list that is not saved yet may be put right later
  final bool mayExceed;

  @override
  State<WorkForm> createState() => _WorkFormState();
}

class _WorkFormState extends State<WorkForm> {
  final _focus = NumerSheetFocusMode();
  late final _name = TextEditingController(text: widget.item?.name);
  late final _weight = TextEditingController(
    text: switch (widget.item) {
      null => '',
      final item => amountText(item.weight),
    },
  );

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    _focus.dispose();
    super.dispose();
  }

  double? get _typedWeight {
    final weight = parseAmount(_weight.text);
    return weight != null && weight >= 0.01 ? weight : null;
  }

  // null where it cannot be saved
  WorkItem? get _item {
    final name = _name.text.trim();
    final weight = _typedWeight;
    if (name.isEmpty || weight == null || weight > fullWeight) return null;
    final item =
        widget.item?.described(name, weight) ??
        WorkItem.fresh(name: name, weight: weight);
    final isOver = totalWeight([...widget.others, item]) > fullWeight;
    return isOver && !widget.mayExceed ? null : item;
  }

  void _save() {
    final item = _item;
    if (item == null || widget.isSaving) return;
    _focus.release();
    widget.onSave(item);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isSaving = widget.isSaving;
    return FocusForm(
      focus: _focus,
      doneLabel: l10n.focusDone,
      bar: Padding(
        padding: const EdgeInsets.only(bottom: NumerSpace.md),
        child: SheetBar(
          title: l10n.workItem,
          onBack: isSaving ? null : widget.onBack,
          actions: [
            SheetBarAction(
              icon: Icons.check_rounded,
              tooltip: l10n.save,
              onPressed: _item == null || isSaving ? null : _save,
            ),
            if (widget.onDelete case final onDelete?)
              SheetBarAction(
                icon: Icons.delete_outline_rounded,
                tooltip: l10n.delete,
                isDestructive: true,
                onPressed: isSaving ? null : onDelete,
              ),
          ],
        ),
      ),
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_focus.hides('name')) _nameField(l10n),
          if (!_focus.isTyping) const SizedBox(height: NumerSpace.md),
          if (!_focus.hides('weight')) _weightField(l10n),
          if (!_focus.hides('weight')) _room(l10n),
        ],
      ),
    );
  }

  Widget _nameField(AppLocalizations l10n) => TextField(
    key: const ValueKey('name'),
    controller: _name,
    focusNode: _focus.nodeFor('name'),
    onChanged: (_) => setState(() {}),
    style: context.text.heading,
    textCapitalization: TextCapitalization.sentences,
    inputFormatters: [LengthLimitingTextInputFormatter(_longestName)],
    decoration: underlinedField(context, label: l10n.workName),
  );

  Widget _weightField(AppLocalizations l10n) => TextField(
    key: const ValueKey('weight'),
    controller: _weight,
    focusNode: _focus.nodeFor('weight'),
    onChanged: (_) => setState(() {}),
    style: context.text.heading,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: amountFormatters,
    decoration: underlinedField(context, label: l10n.workWeight),
  );

  // what is left, or what it adds up to once a weight is typed
  Widget _room(AppLocalizations l10n) {
    final weight = _typedWeight;
    final others = totalWeight(widget.others);
    final free = freeWeight(widget.others);
    final total = others + (weight ?? 0);
    final isOver = weight != null && total > fullWeight + 1e-9;
    final text = weight != null
        ? l10n.workTotal(formatAmount(l10n, total))
        : free > 0
        ? l10n.workFree(formatAmount(l10n, free))
        : '';
    return Padding(
      padding: const EdgeInsets.only(top: NumerSpace.md),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: context.text.label.copyWith(
          fontWeight: FontWeight.w400,
          color: isOver ? Theme.of(context).colorScheme.error : null,
        ),
      ),
    );
  }
}
