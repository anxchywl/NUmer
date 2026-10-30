import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const _copiedFor = Duration(seconds: 2);

// a tap copies it
class CopyTile extends StatefulWidget {
  const CopyTile({
    super.key,
    required this.text,
    this.link,
    this.isLoading = false,
  });

  final String text;

  // what goes to the clipboard when it is longer than what is shown
  final String? link;
  final bool isLoading;

  @override
  State<CopyTile> createState() => _CopyTileState();
}

class _CopyTileState extends State<CopyTile> {
  Timer? _copied;

  @override
  void didUpdateWidget(CopyTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // what was copied is not this text
    if (oldWidget.text != widget.text) _forget();
  }

  @override
  void dispose() {
    _copied?.cancel();
    super.dispose();
  }

  void _forget() {
    _copied?.cancel();
    _copied = null;
  }

  void _copy() {
    NumerFeedback.play(NumerTouch.done);
    Clipboard.setData(ClipboardData(text: widget.link ?? widget.text));
    _copied?.cancel();
    setState(() => _copied = Timer(_copiedFor, () => setState(_forget)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final fade = NumerMotion.of(context, NumerMotion.base);
    return NumerPressable(
      style: NumerPressStyle.tile,
      onTap: widget.isLoading ? null : _copy,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(NumerRadius.tile),
        ),
        child: Row(
          spacing: NumerSpace.md,
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: fade,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.centerLeft,
                  children: [...previous, ?current],
                ),
                child: FittedBox(
                  key: ValueKey(widget.text),
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    widget.text,
                    style: context.text.heading.copyWith(
                      color: widget.isLoading ? scheme.onSurfaceVariant : null,
                    ),
                  ),
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: fade,
              child: widget.isLoading
                  ? _spinner(l10n, scheme)
                  : _copyLabel(l10n),
            ),
          ],
        ),
      ),
    );
  }

  Widget _copyLabel(AppLocalizations l10n) => Semantics(
    liveRegion: _copied != null,
    child: Text(
      _copied == null ? l10n.groupCopyCode : l10n.groupCodeCopied,
      style: context.text.itemStrong.copyWith(
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );

  Widget _spinner(AppLocalizations l10n, ColorScheme scheme) => IconTheme.merge(
    data: IconThemeData(color: scheme.primary),
    child: NumerButtonChild(
      label: '',
      loading: true,
      loadingHint: l10n.loadingHint,
    ),
  );
}
