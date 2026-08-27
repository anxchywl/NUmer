import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/features/gradus/gradus.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/sheet_bar.dart';

import 'work_format.dart';

const _fieldWidth = 120.0;
const _fieldHeight = 72.0;

// the score of one assignment, an empty one takes it away
class MarkForm extends StatefulWidget {
  const MarkForm({
    super.key,
    required this.item,
    required this.isSaving,
    required this.onBack,
    required this.onEdit,
    required this.onSave,
  });

  final WorkItem item;
  final bool isSaving;
  final VoidCallback onBack;
  final VoidCallback onEdit;
  final void Function(double? score, double maximum) onSave;

  @override
  State<MarkForm> createState() => _MarkFormState();
}

class _MarkFormState extends State<MarkForm> {
  late final _score = TextEditingController(
    text: switch (widget.item.score) {
      null => '',
      final score => amountText(score),
    },
  );
  late final _maximum = TextEditingController(
    text: amountText(widget.item.maximum),
  );
  final _scoreNode = FocusNode();
  final _maximumNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scoreNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _score.dispose();
    _maximum.dispose();
    _scoreNode.dispose();
    _maximumNode.dispose();
    super.dispose();
  }

  ({double? score, double maximum})? get _mark {
    final maximum = parseAmount(_maximum.text);
    if (maximum == null || maximum <= 0) return null;
    if (_score.text.trim().isEmpty) return (score: null, maximum: maximum);
    final score = parseAmount(_score.text);
    if (score == null || score < 0 || score > maximum) return null;
    return (score: score, maximum: maximum);
  }

  void _save() {
    final mark = _mark;
    if (mark == null || widget.isSaving) return;
    FocusScope.of(context).unfocus();
    widget.onSave(mark.score, mark.maximum);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isWrong = _mark == null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetBar(
          title: widget.item.name,
          onBack: widget.isSaving ? null : widget.onBack,
          actions: [
            SheetBarAction(
              icon: Icons.edit_outlined,
              tooltip: l10n.edit,
              onPressed: widget.isSaving ? null : widget.onEdit,
            ),
          ],
        ),
        const SizedBox(height: NumerSpace.xl),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: NumerSpace.lg,
          children: [
            Flexible(
              child: _field(
                l10n.workScore,
                _score,
                _scoreNode,
                isWrong: isWrong,
              ),
            ),
            ExcludeSemantics(child: Text('/', style: context.text.figureSmall)),
            Flexible(child: _field(l10n.workMaximum, _maximum, _maximumNode)),
          ],
        ),
        const SizedBox(height: NumerSpace.xl),
        Center(
          child: FilledButton(
            onPressed: isWrong || widget.isSaving ? null : _save,
            child: Text(l10n.focusDone),
          ),
        ),
      ],
    );
  }

  Widget _field(
    String label,
    TextEditingController controller,
    FocusNode node, {
    bool isWrong = false,
  }) {
    final colors = Theme.of(context).colorScheme;
    OutlineInputBorder border(BorderSide side) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(NumerRadius.field),
      borderSide: side,
    );
    return Semantics(
      label: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints.tightFor(
          width: _fieldWidth,
          height: _fieldHeight,
        ),
        child: TextField(
          controller: controller,
          focusNode: node,
          enabled: !widget.isSaving,
          expands: true,
          maxLines: null,
          textAlign: TextAlign.center,
          textAlignVertical: TextAlignVertical.center,
          style: context.text.figure.copyWith(
            color: isWrong ? colors.error : null,
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.singleLineFormatter,
            ...amountFormatters,
          ],
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _save(),
          decoration: InputDecoration(
            filled: true,
            fillColor: colors.surfaceContainerHigh,
            contentPadding: EdgeInsets.zero,
            border: border(BorderSide.none),
            enabledBorder: border(BorderSide.none),
            disabledBorder: border(BorderSide.none),
            focusedBorder: border(BorderSide(color: colors.primary, width: 2)),
          ),
        ),
      ),
    );
  }
}
