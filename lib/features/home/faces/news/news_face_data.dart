import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/features/news/news.dart';
import 'package:numer_app/l10n/app_localizations.dart';

const _considered = 5;

enum NewsFaceStatus { loading, failed, empty, caughtUp, unread }

@immutable
class NewsFaceItem {
  const NewsFaceItem({
    required this.id,
    required this.title,
    required this.meta,
    required this.shortMeta,
    this.body = '',
  });

  factory NewsFaceItem.of(AppLocalizations l10n, FeedItem item, DateTime now) {
    final locale = l10n.localeName;
    final body = item.body;
    final (meta, shortMeta) = _metas(l10n, item, now);
    return NewsFaceItem(
      id: item.id,
      title: item.localized(item.title, locale),
      body: body == null ? '' : item.localized(body, locale),
      meta: meta,
      shortMeta: shortMeta,
    );
  }

  final String id;
  final String title;
  final String body;
  final String meta;

  // for the narrow card
  final String shortMeta;
}

@immutable
class NewsFaceData {
  const NewsFaceData({
    required this.status,
    this.unread = const [],
    this.staleLine,
  });

  factory NewsFaceData.of(
    FeedRepository feed, {
    required Set<String> read,
    required AppLocalizations l10n,
    required DateTime now,
  }) {
    if (feed.items.isEmpty) {
      return NewsFaceData(
        status: feed.fetchedAt != null
            ? NewsFaceStatus.empty
            : feed.lastRefreshFailed
            ? NewsFaceStatus.failed
            : NewsFaceStatus.loading,
      );
    }
    // the feed is already in its order, pinned first
    final unread = [
      for (final item in feed.items.take(_considered))
        if (!read.contains(item.id)) NewsFaceItem.of(l10n, item, now),
    ];
    final fetchedAt = feed.fetchedAt;
    return NewsFaceData(
      status: unread.isEmpty ? NewsFaceStatus.caughtUp : NewsFaceStatus.unread,
      unread: unread,
      staleLine: feed.lastRefreshFailed && fetchedAt != null
          ? newsUpdatedLine(l10n, now.difference(fetchedAt))
          : null,
    );
  }

  final NewsFaceStatus status;
  final List<NewsFaceItem> unread;

  // set when the last refresh failed, how old the news are
  final String? staleLine;
}

(String, String) _metas(AppLocalizations l10n, FeedItem item, DateTime now) {
  final startsAt = item.startsAt;
  if (item.kind == FeedKind.event) {
    if (startsAt == null) return (l10n.newsKindEvent, l10n.newsKindEvent);
    final when = DateFormat(
      'EEE d MMM, HH:mm',
      l10n.localeName,
    ).format(startsAt.toLocal());
    return ('${l10n.newsKindEvent}, $when', when);
  }
  final day = _day(l10n, item.publishedAt.toLocal(), now);
  if (item.pinned) return (l10n.homeNewsPinnedPosted(day), l10n.newsPinned);
  final posted = l10n.homeNewsPosted(day);
  return (posted, posted);
}

String _day(AppLocalizations l10n, DateTime day, DateTime now) =>
    switch (now.calendarDaysSince(day)) {
      0 => l10n.homeNewsToday,
      1 => l10n.homeNewsYesterday,
      _ => DateFormat('d MMM', l10n.localeName).format(day),
    };
