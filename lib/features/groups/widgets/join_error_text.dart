import 'package:numer_app/features/groups/data/join_failure.dart';
import 'package:numer_app/l10n/app_localizations.dart';

String joinErrorText(AppLocalizations l10n, Object error) => switch (error) {
  JoinLimitReached() => l10n.joinLimitReached,
  InviteGone() => l10n.inviteGone,
  _ => l10n.joinError,
};
