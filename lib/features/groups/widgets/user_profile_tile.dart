import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../data/public_profile_source.dart';
import '../models/public_profile.dart';
import 'manage/member_menu.dart';

// a longer label breaks into lines and leaves the name its room
const _labelRoom = 120.0;
const _minHeight = 64.0;
const _arrow = 20.0;
const _avatar = 48.0;
const _gap = 14.0;

// a tile that follows the public profile of a member
class UserProfileTile extends StatefulWidget {
  const UserProfileTile({
    super.key,
    required this.userId,
    this.label,
    this.actions = const [],
  });

  final String userId;
  final String? label;

  // what a hold offers
  final List<MemberAction> actions;

  @override
  State<UserProfileTile> createState() => _UserProfileTileState();
}

// kept while scrolled away, so names do not load again on the way back
class _UserProfileTileState extends State<UserProfileTile>
    with AutomaticKeepAliveClientMixin {
  late Stream<PublicProfile?> _profile = _watch();

  @override
  bool get wantKeepAlive => true;

  @override
  void didUpdateWidget(UserProfileTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) _profile = _watch();
  }

  Stream<PublicProfile?> _watch() =>
      context.read<PublicProfileSource>().watch(widget.userId);

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return StreamBuilder<PublicProfile?>(
      stream: _profile,
      builder: (context, snapshot) => NumerStepMorph(
        hasSize: false,
        child: KeyedSubtree(
          key: ValueKey(snapshot.connectionState == ConnectionState.waiting),
          child: snapshot.connectionState == ConnectionState.waiting
              ? MemberTileSkeleton(label: widget.label)
              : _tile(context, snapshot.hasError ? null : snapshot.data),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, PublicProfile? profile) {
    final known = profile?.profileName ?? '';
    final name = known.isEmpty
        ? AppLocalizations.of(context)!.memberFallbackName
        : known;
    final major = profile?.major ?? '';
    final scheme = Theme.of(context).colorScheme;
    final turn = NumerMotion.of(context, NumerMotion.base);
    return MemberMenu(
      name: name,
      actions: widget.actions,
      builder: (context, isOpen) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _minHeight),
        child: Row(
          children: [
            UniversalAvatar(
              name: name,
              avatarIndex: profile?.avatarIndex,
              avatarColorValue: profile?.avatarColorValue,
              avatarImageBase64: profile?.avatarImageBase64,
              size: _avatar,
            ),
            const SizedBox(width: _gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: context.text.itemStrong),
                  if (major.isNotEmpty) Text(major, style: context.text.label),
                ],
              ),
            ),
            if (widget.label case final label?) ...[
              const SizedBox(width: NumerSpace.sm),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _labelRoom),
                child: AnimatedDefaultTextStyle(
                  duration: turn,
                  textAlign: TextAlign.end,
                  style: context.text.label.copyWith(
                    color: isOpen ? scheme.primary : null,
                  ),
                  child: Text(label),
                ),
              ),
              if (widget.actions.isNotEmpty)
                AnimatedRotation(
                  turns: isOpen ? 0.5 : 0,
                  duration: turn,
                  curve: NumerMotion.enter,
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: _arrow,
                    color: isOpen ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

// a member whose profile is still on its way, the role is known before
class MemberTileSkeleton extends StatelessWidget {
  const MemberTileSkeleton({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: _minHeight),
    child: Row(
      children: [
        Expanded(
          child: NumerSkeletonShape(
            child: Row(
              children: [
                const NumerSkeletonBox.circle(_avatar),
                const SizedBox(width: _gap),
                Expanded(
                  child: Column(
                    children: [
                      NumerSkeletonLine(context.text.itemStrong, share: 0.5),
                      NumerSkeletonLine(context.text.label, share: 0.7),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (label case final label?) ...[
          const SizedBox(width: NumerSpace.sm),
          Text(label, style: context.text.label),
        ],
      ],
    ),
  );
}
