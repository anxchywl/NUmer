import 'package:flutter/material.dart';

import 'package:numer_app/core/links/invite_link.dart';
import 'package:numer_app/shared/widgets/copy_tile.dart';

// the link itself, null while it is on its way
class InviteLinkTile extends StatelessWidget {
  const InviteLinkTile({super.key, required this.token});

  final String? token;

  @override
  Widget build(BuildContext context) => switch (token) {
    null => const CopyTile(text: '$inviteHost/g/', isLoading: true),
    final token => CopyTile(
      text: inviteText(token),
      link: inviteUri(token).toString(),
    ),
  };
}
