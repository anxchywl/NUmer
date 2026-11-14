import 'package:intl/intl.dart';

import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';

import 'upcoming_face_data.dart';

class UpcomingTexts {
  const UpcomingTexts(this.l10n, this.data);

  final AppLocalizations l10n;
  final UpcomingFaceData data;

  String day(UpcomingItem item) => switch (data.daysUntil(item)) {
    0 => l10n.today,
    1 => l10n.tomorrow,
    _ => toBeginningOfSentenceCase(
      DateFormat.MMMEd(l10n.localeName).format(item.startsAt.toLocal()),
    ),
  };

  String time(UpcomingItem item) =>
      DateFormat.Hm(l10n.localeName).format(item.startsAt.toLocal());

  // modules store no place, so the kind of the item stands in for it
  String kind(UpcomingItem item) => item.isCancelled
      ? l10n.homeUpcomingCancelled
      : switch (item.kind) {
          UpcomingKind.pianoBooking => l10n.homeUpcomingBooking,
          UpcomingKind.eventReminder => l10n.homeUpcomingEvent,
        };

  String semantics(UpcomingItem item) {
    final minutes = item == data.next ? data.minutesLeft : null;
    return [
      if (minutes != null) ...[
        l10n.homeUpcomingSoon,
        formatDuration(l10n, minutes * 60),
      ] else ...[
        day(item),
        time(item),
      ],
      item.title,
      kind(item),
    ].join(', ');
  }
}
