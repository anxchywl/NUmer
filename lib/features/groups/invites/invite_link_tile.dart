import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/links/invite_link.dart';
import 'package:numer_app/l10n/app_localizations.dart';

const _copiedFor = Duration(seconds: 2);

// the link itself, a tap copies it, null while it is on its way
class InviteLinkTile extends StatefulWidget {
  const InviteLinkTile({super.key, required this.token});

  final String? token;

  @override
  State<InviteLinkTile> createState() => _InviteLinkTileState();
}

class _InviteLinkTileState extends State<InviteLinkTile> {
  Timer? _copied;

  @override
  void didUpdateWidget(InviteLinkTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // what was copied is not this link
    if (oldWidget.token != widget.token) _forget();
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

  void _copy(String token) {
    HapticFeedback.lightImpact();
    Clipboard.setData(ClipboardData(text: inviteUri(token).toString()));
    _copied?.cancel();
    setState(() => _copied = Timer(_copiedFor, () => setState(_forget)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final token = widget.token;
    final fade = NumerMotion.of(context, NumerMotion.base);
    return NumerPressable(
      style: NumerPressStyle.tile,
      onTap: token == null ? null : () => _copy(token),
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
                  key: ValueKey(token),
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    token == null ? '$inviteHost/g/' : inviteText(token),
                    style: context.text.heading.copyWith(
                      color: token == null ? scheme.onSurfaceVariant : null,
                    ),
                  ),
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: fade,
              child: token == null ? _spinner(l10n, scheme) : _copyLabel(l10n),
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
