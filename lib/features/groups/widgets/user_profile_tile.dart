import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../data/public_profile_source.dart';
import '../models/public_profile.dart';

// a longer label breaks into lines and leaves the name its room
const _labelRoom = 120.0;

// a tile that follows the public profile of a member
class UserProfileTile extends StatefulWidget {
  const UserProfileTile({
    super.key,
    required this.userId,
    this.label,
    this.actions = const [],
  });

  final String userId;
  final Widget? label;
  final List<Widget> actions;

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
      builder: (context, snapshot) =>
          _tile(context, snapshot.hasError ? null : snapshot.data),
    );
  }

  Widget _tile(BuildContext context, PublicProfile? profile) {
    final known = profile?.profileName ?? '';
    final name = known.isEmpty
        ? AppLocalizations.of(context)!.memberFallbackName
        : known;
    final major = profile?.major ?? '';
    return Container(
      constraints: const BoxConstraints(minHeight: 76),
      padding: EdgeInsets.fromLTRB(
        NumerSpace.lg,
        14,
        widget.actions.isEmpty ? NumerSpace.lg : NumerSpace.xs,
        14,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(NumerRadius.tile),
      ),
      child: Row(
        children: [
          UniversalAvatar(
            name: name,
            avatarIndex: profile?.avatarIndex,
            avatarColorValue: profile?.avatarColorValue,
            avatarImageBase64: profile?.avatarImageBase64,
            size: 48,
          ),
          const SizedBox(width: 14),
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
              child: label,
            ),
          ],
          ...widget.actions,
        ],
      ),
    );
  }
}
