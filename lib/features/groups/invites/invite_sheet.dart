import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:numer_app/core/links/invite_link.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/centred_box.dart';
import 'package:numer_app/shared/widgets/mode_switch.dart';
import 'package:numer_app/shared/widgets/spring_size.dart';

import '../data/group_invites.dart';
import '../models/group_invite.dart';
import '../widgets/group_button.dart';
import 'invite_link_tile.dart';

const _lifetimes = [1, 7, 30, 0];

Future<void> showInviteSheet(
  BuildContext context, {
  required String groupId,
  required bool isPublic,
}) => showNumerSheet<void>(
  context,
  title: AppLocalizations.of(context)!.inviteFriends,
  builder: (_) => InviteSheet(groupId: groupId, isPublic: isPublic),
);

// the link of a group, and for a private one how long it works
class InviteSheet extends StatefulWidget {
  const InviteSheet({super.key, required this.groupId, required this.isPublic});

  final String groupId;
  final bool isPublic;

  @override
  State<InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends State<InviteSheet> {
  GroupInvite? _invite;
  bool _failed = false;

  // shown before the server agrees
  int? _wantedLifetime;
  bool _isReplacing = false;
  String? _error;

  bool get _isBusy => _wantedLifetime != null || _isReplacing;

  GroupInvites get _invites => context.read<GroupInvites>();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final invite = await _invites.of(widget.groupId);
      if (mounted) setState(() => _invite = invite);
    } on Exception {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _change(
    Future<GroupInvite> Function() change, {
    required bool Function(GroupInvite) isDone,
  }) async {
    final invites = _invites;
    GroupInvite? invite;
    try {
      invite = await change();
    } on Exception {
      invite = await _reread(invites);
    }
    if (!mounted) return;
    setState(() {
      _invite = invite;
      _failed = invite == null;
      _error = invite == null || isDone(invite)
          ? null
          : AppLocalizations.of(context)!.inviteChangeFailed;
      _wantedLifetime = null;
      _isReplacing = false;
    });
  }

  // the server may have made the change although the answer got lost
  Future<GroupInvite?> _reread(GroupInvites invites) async {
    try {
      return await invites.of(widget.groupId);
    } on Exception {
      return null;
    }
  }

  void _setLifetime(int days) {
    if (_isBusy || days == _invite!.lifetimeDays) return;
    HapticFeedback.selectionClick();
    setState(() => _wantedLifetime = days);
    unawaited(
      _change(
        () => _invites.setLifetime(widget.groupId, days),
        isDone: (invite) => invite.lifetimeDays == days,
      ),
    );
  }

  Future<void> _replace() async {
    if (_isBusy) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showConfirmBox(
      context,
      title: l10n.inviteReplaceTitle,
      body: l10n.inviteReplaceBody,
      verb: l10n.inviteReplaceVerb,
    );
    if (!confirmed || !mounted || _isBusy) return;
    setState(() => _isReplacing = true);
    final old = _invite?.token;
    await _change(
      () => _invites.replace(widget.groupId),
      isDone: (invite) => invite.token != old,
    );
  }

  void _share(BuildContext button) {
    final box = button.findRenderObject()! as RenderBox;
    unawaited(
      SharePlus.instance.share(
        ShareParams(
          uri: inviteUri(_invite!.token),
          // an ipad points the share menu at the button
          sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: NumerSpace.lg),
      child: _failed
          ? NumerErrorState(
              message: l10n.inviteLoadFailed,
              retryLabel: l10n.retry,
              onRetry: () {
                setState(() => _failed = false);
                unawaited(_load());
              },
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.isPublic
                      ? l10n.invitePublicNote
                      : l10n.invitePrivateNote,
                  style: context.text.label,
                ),
                const SizedBox(height: NumerSpace.lg),
                InviteLinkTile(token: _isReplacing ? null : _invite?.token),
                if (!widget.isPublic) ..._time(l10n),
                const SizedBox(height: NumerSpace.xl),
                Builder(
                  builder: (button) => GroupButton(
                    label: l10n.inviteShare,
                    onTap: _invite == null || _isReplacing
                        ? null
                        : () => _share(button),
                  ),
                ),
                if (!widget.isPublic) _replaceAction(l10n),
              ],
            ),
    );
  }

  List<Widget> _time(AppLocalizations l10n) {
    final days = _wantedLifetime ?? _invite?.lifetimeDays ?? 7;
    return [
      const SizedBox(height: NumerSpace.xl),
      Semantics(
        header: true,
        child: Text(l10n.inviteWorksFor, style: context.text.itemStrong),
      ),
      const SizedBox(height: NumerSpace.sm),
      IgnorePointer(
        ignoring: _invite == null || _isBusy,
        child: ModeSwitch(
          labels: [
            for (final days in _lifetimes)
              days == 0 ? l10n.inviteAlways : l10n.inviteDays(days),
          ],
          selected: _lifetimes.indexOf(days),
          onSelect: (index) => _setLifetime(_lifetimes[index]),
        ),
      ),
      const SizedBox(height: NumerSpace.sm),
      SpringSize(child: _until(l10n)),
    ];
  }

  Widget _until(AppLocalizations l10n) {
    final error = _error;
    if (error != null) {
      return Semantics(
        liveRegion: true,
        child: Text(
          error,
          style: context.text.label.copyWith(
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      );
    }
    final end = _wantedLifetime == null ? _invite?.expiresAt : null;
    return Text(
      end == null
          ? _invite?.lifetimeDays == 0 && _wantedLifetime == null
                ? l10n.inviteNoEnd
                : ''
          : l10n.inviteUntil(
              DateFormat.MMMd(l10n.localeName).add_Hm().format(end),
            ),
      style: context.text.label,
    );
  }

  Widget _replaceAction(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.only(top: NumerSpace.xs),
    child: NumerPressable(
      onTap: _invite == null || _isBusy ? null : _replace,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        alignment: Alignment.center,
        child: Text(
          l10n.inviteReplace,
          style: context.text.itemStrong.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ),
  );
}
