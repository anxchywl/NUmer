import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';
import 'package:numer_ui/numer_ui.dart';

class ReflectionBottomSheet extends StatefulWidget {
  final String sessionId;
  final int durationSeconds;

  const ReflectionBottomSheet({
    super.key,
    required this.sessionId,
    required this.durationSeconds,
  });

  static int _open = 0;
  static bool get isOpen => _open > 0;

  @override
  State<ReflectionBottomSheet> createState() => _ReflectionBottomSheetState();
}

class _ReflectionBottomSheetState extends State<ReflectionBottomSheet> {
  final TextEditingController _controller = TextEditingController();
  final _focus = NumerSheetFocusMode();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    ReflectionBottomSheet._open++;
  }

  @override
  void dispose() {
    ReflectionBottomSheet._open--;
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _durationString {
    final d = Duration(seconds: widget.durationSeconds);
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final l10n = AppLocalizations.of(context)!;
    if (h > 0) {
      return '$h ${l10n.hour} $m ${l10n.minute}';
    } else {
      return '$m ${l10n.minute}';
    }
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      await context.read<AppState>().saveSessionNotes(
        id: widget.sessionId,
        notes: _controller.text,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        showAppMessage(
          context,
          AppLocalizations.of(context)!.failedToSaveReflection(e.toString()),
          isError: true,
        );
      }
    }
  }

  void _skip() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) =>
      SheetFocusBuilder(focus: _focus, builder: _sheet);

  Widget _sheet(BuildContext context) {
    final chrome = _focus.hidesChrome;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NumerFocusFold(hidden: chrome, child: _title(context)),
          NumerFocusGap(hidden: chrome),
          _field(context),
          const SizedBox(height: 16),
          _actions(context),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _title(BuildContext context) {
    return Text(
      AppLocalizations.of(context)!.sessionFinished(_durationString),
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
      textAlign: TextAlign.center,
    );
  }

  Widget _field(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: _focus.nodeFor('notes'),
      autofocus: true,
      decoration: InputDecoration(
        hintText: AppLocalizations.of(context)!.whatDidYouWorkOn,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      minLines: 1,
      maxLines: 3,
      textCapitalization: TextCapitalization.sentences,
      inputFormatters: [
        LengthLimitingTextInputFormatter(160),
        FilteringTextInputFormatter.allow(
          RegExp(r'[\p{L}\p{N} ,.]', unicode: true),
        ),
      ],
    );
  }

  Widget _actions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (!_focus.hidesChrome) ...[
          TextButton(
            onPressed: _skip,
            child: Text(AppLocalizations.of(context)!.skip),
          ),
          const SizedBox(width: 8),
        ],
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: NumerButtonChild(
            label: AppLocalizations.of(context)!.save,
            loading: _isSaving,
            loadingHint: AppLocalizations.of(context)!.loadingHint,
          ),
        ),
      ],
    );
  }
}
