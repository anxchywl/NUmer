import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';

import 'universal_avatar.dart';

// the picture of the signed in user
class OwnAvatar extends StatelessWidget {
  const OwnAvatar({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return UniversalAvatar(
      name: state.profileName,
      avatarIndex: state.profileAvatarIndex,
      avatarColorValue: state.profileAvatarColorValue,
      avatarImageBytes: state.profileAvatarImage,
      size: size,
    );
  }
}
