import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/news/news.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../../grid/home_widget.dart';
import 'news_face_data.dart';
import 'news_face_view.dart';
import 'news_read_store.dart';

// home refreshes the feed itself, this tile only shows it
class NewsFace extends StatelessWidget {
  const NewsFace({super.key, required this.size, required this.openInModule});

  final HomeWidgetSize size;
  final bool Function(BuildContext, FeedItem) openInModule;

  @override
  Widget build(BuildContext context) {
    final uid = context.select<AuthController, String>(
      (auth) => auth.currentUser?.uid ?? '',
    );
    final feed = context.watch<FeedRepository>();
    final store = context.watch<NewsReadStore>();
    void markRead(String id) =>
        store.markRead(uid, id, feedIds: feed.items.map((item) => item.id));
    return NewsFaceView(
      size: size,
      data: NewsFaceData.of(
        feed,
        read: store.read(uid),
        l10n: AppLocalizations.of(context)!,
        now: DateTime.now(),
      ),
      onOpenAll: () => Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          builder: (_) => NewsScreen(openInModule: openInModule),
        ),
      ),
      onOpen: (id) {
        final item = feed.items.firstWhere((item) => item.id == id);
        openNewsItem(context, item, openInModule);
        markRead(id);
      },
      onDone: markRead,
    );
  }
}

class NewsFaceExample extends StatelessWidget {
  const NewsFaceExample({super.key, required this.size});

  final HomeWidgetSize size;

  @override
  Widget build(BuildContext context) => NewsFaceView(
    size: size,
    data: newsExample(AppLocalizations.of(context)!),
  );
}

NewsFaceData newsExample(AppLocalizations l10n) {
  final item = NewsFaceItem(
    id: 'example',
    title: l10n.homeExampleNewsTitle,
    body: l10n.homeExampleNewsBody,
    meta: l10n.homeNewsPinnedPosted(l10n.homeNewsToday),
    shortMeta: l10n.newsPinned,
  );
  // only the first is readable, the others are edges under it
  return NewsFaceData(
    status: NewsFaceStatus.unread,
    unread: List.filled(3, item),
  );
}
