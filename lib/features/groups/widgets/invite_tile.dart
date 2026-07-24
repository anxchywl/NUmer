import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/l10n/app_localizations.dart';

import '../data/group_service.dart';
import '../models/group.dart';

const _copiedFor = Duration(seconds: 2);

// for somebody who is alone in a group, only admins may read its code
class InviteTile extends StatefulWidget {
  const InviteTile({
    super.key,
    required this.group,
    required this.isAdmin,
    required this.onManage,
  });

  final Group group;
  final bool isAdmin;
  final VoidCallback onManage;

  @override
  State<InviteTile> createState() => _InviteTileState();
}

class _InviteTileState extends State<InviteTile> {
  String? _code;
  Timer? _copied;

  @override
  void initState() {
    super.initState();
    _loadCode();
  }

  @override
  void didUpdateWidget(InviteTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.group.updatedAt != widget.group.updatedAt ||
        oldWidget.group.visibility != widget.group.visibility ||
        oldWidget.isAdmin != widget.isAdmin) {
      _loadCode();
    }
  }

  @override
  void dispose() {
    _copied?.cancel();
    super.dispose();
  }

  Future<void> _loadCode() async {
    if (widget.group.isPublic || !widget.isAdmin) return;
    String? code;
    try {
      code = await context.read<GroupService>().getGroupJoinCode(
        widget.group.id,
      );
    } on Object {
      // without the code the tile opens the settings instead
      return;
    }
    if (mounted) setState(() => _code = code);
  }

  void _copy(String code) {
    Clipboard.setData(ClipboardData(text: code));
    _copied?.cancel();
    setState(() {
      _copied = Timer(_copiedFor, () => setState(() => _copied = null));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final code = widget.group.isPublic || !widget.isAdmin ? null : _code;
    final note = code ?? (widget.group.isPublic ? l10n.groupAloneNote : null);
    return NumerPressable(
      style: NumerPressStyle.tile,
      onTap: code == null ? widget.onManage : () => _copy(code),
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.symmetric(
          horizontal: NumerSpace.lg,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(NumerRadius.tile),
        ),
        child: Row(
          spacing: NumerSpace.md,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    code == null ? l10n.groupAlone : l10n.groupInvite,
                    style: code == null
                        ? context.text.itemStrong
                        : context.text.label,
                  ),
                  if (note != null)
                    Text(
                      note,
                      style: code == null
                          ? context.text.label
                          : context.text.heading,
                    ),
                ],
              ),
            ),
            if (code != null)
              Semantics(
                liveRegion: _copied != null,
                child: Text(
                  _copied == null ? l10n.groupCopyCode : l10n.groupCodeCopied,
                  style: context.text.itemStrong.copyWith(
                    color: scheme.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
