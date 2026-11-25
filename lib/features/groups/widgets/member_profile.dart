import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import '../models/group_statistics.dart';
import '../models/public_profile.dart';
import 'leaderboard/member_avatar.dart';

const _avatar = 64.0;

class MemberProfile extends StatelessWidget {
  const MemberProfile({
    super.key,
    required this.member,
    required this.profile,
    this.isLoading = false,
  });

  final MemberStudyData member;
  final PublicProfile? profile;

  // the profile has not answered yet
  final bool isLoading;

  void _copy(BuildContext context, String contact) {
    Clipboard.setData(ClipboardData(text: contact));
    showAppMessage(context, AppLocalizations.of(context)!.copiedToClipboard);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final major = profile?.major ?? '';
    final goal = profile?.profileGoal ?? '';
    final contact = profile?.profileContact ?? '';
    return Row(
      spacing: NumerSpace.lg,
      // what is tapped under the contact would push the picture down
      crossAxisAlignment: contact.isEmpty
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        MemberAvatar(member: member, size: _avatar, isLive: true),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  member.name.isEmpty ? l10n.memberFallbackName : member.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.figureSmall,
                ),
              ),
              if (isLoading)
                NumerSkeletonShape(
                  child: NumerSkeletonLine(context.text.item, share: 0.6),
                ),
              if (major.isNotEmpty)
                Text(
                  major,
                  style: context.text.item.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              if (goal.isNotEmpty)
                Text(
                  goal,
                  style: context.text.label.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
              if (contact.isNotEmpty) _contact(context, contact),
            ],
          ),
        ),
      ],
    );
  }

  Widget _contact(BuildContext context, String contact) => NumerPressable(
    onTap: () => _copy(context, contact),
    child: Container(
      constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          contact,
          style: context.text.labelStrong.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    ),
  );
}
