import 'package:events_feature/app.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:numer_app/l10n/app_localizations.dart';

Widget sampleEvents(AppLocalizations words, DateTime now) =>
    EventsFeature.sample(
      events: [
        for (final (index, (name, place, time, end)) in [
          (words.tourGames, words.tourLounge, '19:00', '22:00'),
          (words.tourConcert, words.tourAtrium, '18:00', '20:00'),
          (words.tourWinterRun, words.tourCenter, '10:00', '12:00'),
        ].indexed)
          {
            'id': index + 1,
            'public_token': 'tour-event-$index',
            'title': name,
            'description': '',
            'event_date': DateFormat(
              'yyyy-MM-dd',
            ).format(now.add(Duration(days: index + 1))),
            'event_time': time,
            'event_end_time': end,
            'location': place,
            'category': 'other',
            'organizer_name': 'NU',
            'status': 'approved',
            'cover_url': 'asset:assets/tour/event_${index + 1}.webp',
          },
      ],
    );
