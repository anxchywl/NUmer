import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:muto_feature/muto_feature.dart';
import 'package:numer_app/l10n/app_localizations.dart';

Widget sampleMarket(AppLocalizations words, DateTime now) {
  final dependencies = createHostSample(
    jsonEncode({
      'viewer': {
        'user_id': 'tour-student',
        'display_name': words.tourStudent,
        'is_verified': true,
      },
      'listings': [
        for (final (index, (name, category, price)) in [
          (words.tourLamp, 'dorm', 4500),
          (words.tourBike, 'sports', 95000),
          (words.tourBook, 'textbooks', 8000),
          (words.tourKettle, 'dorm', 0),
          (words.tourHeadphones, 'electronics', 12000),
        ].indexed)
          {
            'id': 'tour-listing-$index',
            'version': 1,
            'kind': price == 0 ? 'giveaway' : 'sale',
            'status': 'active',
            'title': name,
            if (index == 0) 'description': words.tourLampNote,
            'condition': 'good',
            'category': category,
            if (price != 0) 'price': {'minor_units': price, 'currency': 'KZT'},
            'images': [
              {'id': 'sample-0${index + 1}', 'version': 'v1'},
            ],
            'contact': {
              'telegram_username': 'tour_student',
              'whatsapp_phone': '+70000000000',
            },
            'seller_id': 'tour-seller-$index',
            'seller_display_name': [
              words.tourAmina,
              words.tourDaniyar,
              words.tourMadi,
            ][index % 3],
            'created_at': now
                .toUtc()
                .subtract(Duration(hours: index + 2))
                .toIso8601String(),
            'updated_at': now
                .toUtc()
                .subtract(Duration(hours: index + 2))
                .toIso8601String(),
          },
      ],
    }),
    pictures: {
      for (var index = 1; index <= 5; index++)
        'sample-0$index': 'assets/tour/item_$index.webp',
    },
  );
  return MutoFeature(
    dependencies: dependencies,
    config: const MutoConfig.sample(),
    session: MutoHostSession(
      idToken: ({bool forceRefresh = false}) async => 'tour',
      accountId: 'tour-student',
      onSessionExpired: () async => false,
    ),
  );
}
