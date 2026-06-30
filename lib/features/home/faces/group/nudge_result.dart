import 'package:numer_app/l10n/app_localizations.dart';

enum NudgeResult {
  sent,
  dailyLimit,
  disabled,
  unreachable,
  failed;

  // the service passes on the words of the sendNudge function and no code
  factory NudgeResult.refused(String message) => switch (message) {
    'Daily nudge limit reached.' => dailyLimit,
    'This member has disabled nudges.' => disabled,
    'This member cannot receive nudges right now.' => unreachable,
    _ => failed,
  };

  // null when there is nothing to say
  String? message(AppLocalizations l10n) => switch (this) {
    sent => null,
    dailyLimit => l10n.homeNudgeDailyLimit,
    disabled => l10n.userProhibitedNudge,
    unreachable => l10n.memberCannotReceiveNudges,
    failed => l10n.homeNudgeFailed,
  };
}
