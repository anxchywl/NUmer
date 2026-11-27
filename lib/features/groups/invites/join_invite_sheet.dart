import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/links/invite_inbox.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../data/group_invites.dart';
import '../data/join_failure.dart';
import '../models/group_invite.dart';
import '../widgets/group_arrival.dart';
import '../widgets/group_button.dart';
import '../widgets/groups_page.dart';
import '../widgets/join_error_text.dart';

enum InviteOutcome { joined, alreadyIn }

// null when it was closed without joining
Future<InviteOutcome?> showJoinInviteSheet(
  BuildContext context,
  String token, {
  VoidCallback? onLateJoin,
}) => showNumerFormSheet<InviteOutcome>(
  context,
  builder: (_) => JoinInviteSheet(token: token, onLateJoin: onLateJoin),
);

// the group behind a link, before you are in it
class JoinInviteSheet extends StatefulWidget {
  const JoinInviteSheet({super.key, required this.token, this.onLateJoin});

  final String token;

  // the join went through after the sheet was closed
  final VoidCallback? onLateJoin;

  @override
  State<JoinInviteSheet> createState() => _JoinInviteSheetState();
}

class _JoinInviteSheetState extends State<JoinInviteSheet> {
  late String _token = widget.token;
  InvitedGroup? _group;
  Object? _failure;
  bool _isJoining = false;
  bool _hasJoined = false;
  String? _joinError;

  @override
  void initState() {
    super.initState();
    InviteInbox.instance.addListener(_openNext);
    unawaited(_load());
  }

  @override
  void dispose() {
    InviteInbox.instance.removeListener(_openNext);
    super.dispose();
  }

  // another link opened over this sheet takes its place, a running join ends first
  void _openNext() {
    if (_isJoining) return;
    final token = InviteInbox.instance.take();
    if (token == null) return;
    _token = token;
    _reload();
  }

  void _reload() {
    setState(() => _group = _failure = _joinError = null);
    unawaited(_load());
  }

  Future<void> _load() async {
    final token = _token;
    final invites = context.read<GroupInvites>();
    try {
      final group = await invites.preview(token);
      if (mounted && token == _token) setState(() => _group = group);
    } on Exception catch (error) {
      if (mounted && token == _token) setState(() => _failure = error);
    }
  }

  Future<void> _join() async {
    final l10n = AppLocalizations.of(context)!;
    final onLateJoin = widget.onLateJoin;
    setState(() {
      _isJoining = true;
      _joinError = null;
    });
    try {
      await context.read<GroupInvites>().join(_token);
      if (!mounted || !(ModalRoute.of(context)?.isActive ?? false)) {
        onLateJoin?.call();
        return;
      }
      LatestJoin.instance.add();
      NumerFeedback.play(NumerTouch.done);
      setState(() => _hasJoined = true);
      await Future<void>.delayed(joinedHold);
      if (mounted) _close(InviteOutcome.joined);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _isJoining = false;
        // the link can end while the sheet is open
        if (error is InviteGone) {
          _group = null;
          _failure = error;
        } else {
          _joinError = joinErrorText(l10n, error);
        }
      });
      _openNext();
    }
  }

  void _close([InviteOutcome? outcome]) => closeGroupsPage(context, outcome);

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: NumerStepMorph(
      child: SingleChildScrollView(
        key: ValueKey((_token, _group == null, _failure)),
        padding: const EdgeInsets.fromLTRB(
          NumerSpace.xl,
          NumerSpace.sm,
          NumerSpace.xl,
          NumerSpace.xl,
        ),
        child: _body(AppLocalizations.of(context)!),
      ),
    ),
  );

  Widget _body(AppLocalizations l10n) {
    final group = _group;
    if (group != null) return _invited(l10n, group);
    return switch (_failure) {
      null => const _InvitedSkeleton(),
      InviteGone() => _message(
        l10n.inviteGone,
        l10n.inviteGoneNote,
        GroupButton(label: l10n.close, isTonal: true, onTap: _close),
      ),
      JoinLimitReached() => _message(
        l10n.inviteTooMany,
        l10n.inviteTooManyNote,
        GroupButton(label: l10n.close, isTonal: true, onTap: _close),
      ),
      _ => _message(
        l10n.inviteOpenFailed,
        l10n.inviteOpenFailedNote,
        GroupButton(label: l10n.retry, onTap: _reload),
      ),
    };
  }

  Widget _message(String title, String note, Widget action) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(title, textAlign: TextAlign.center, style: context.text.heading),
      const SizedBox(height: NumerSpace.sm),
      Text(note, textAlign: TextAlign.center, style: context.text.label),
      const SizedBox(height: NumerSpace.xxl),
      action,
    ],
  );

  Widget _invited(AppLocalizations l10n, InvitedGroup group) {
    final kind = group.isPublic ? l10n.publicGroup : l10n.privateGroup;
    final error = _joinError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            group.name,
            textAlign: TextAlign.center,
            style: context.text.figure,
          ),
        ),
        const SizedBox(height: NumerSpace.xs),
        Text(
          '$kind · ${l10n.membersCount(group.memberCount)}',
          textAlign: TextAlign.center,
          style: context.text.label,
        ),
        if (group.description.isNotEmpty) ...[
          const SizedBox(height: NumerSpace.lg),
          Text(
            group.description,
            textAlign: TextAlign.center,
            style: context.text.item.copyWith(fontWeight: FontWeight.w400),
          ),
        ],
        const SizedBox(height: NumerSpace.xxl),
        GroupButton(
          label: group.isMember ? l10n.inviteOpenGroup : l10n.joinGroup,
          isLoading: _isJoining && !_hasJoined,
          isDone: _hasJoined,
          onTap: group.isMember ? () => _close(InviteOutcome.alreadyIn) : _join,
        ),
        const SizedBox(height: NumerSpace.md),
        Semantics(
          liveRegion: error != null,
          child: Text(
            error ?? (group.isMember ? l10n.inviteAlreadyIn : l10n.inviteShows),
            textAlign: TextAlign.center,
            style: context.text.label.copyWith(
              color: error == null ? null : Theme.of(context).colorScheme.error,
            ),
          ),
        ),
      ],
    );
  }
}

class _InvitedSkeleton extends StatelessWidget {
  const _InvitedSkeleton();

  @override
  Widget build(BuildContext context) => NumerSkeletonShape(
    child: Column(
      children: [
        NumerSkeletonLine(context.text.figure, width: 200),
        const SizedBox(height: NumerSpace.xs),
        NumerSkeletonLine(context.text.label, width: 144),
        const SizedBox(height: NumerSpace.lg),
        NumerSkeletonLine(context.text.item, width: 176),
        const SizedBox(height: NumerSpace.xxl),
        const NumerSkeletonBox(
          width: double.infinity,
          height: groupButtonHeight,
          radius: NumerRadius.full,
        ),
        const SizedBox(height: NumerSpace.md),
        NumerSkeletonLine(context.text.label, width: 224),
      ],
    ),
  );
}
