import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/home/faces/news/news_face.dart';
import 'package:numer_app/features/home/faces/news/news_face_data.dart';
import 'package:numer_app/features/home/faces/news/news_face_view.dart';
import 'package:numer_app/features/home/faces/news/news_read_store.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';
import 'package:numer_app/features/news/news.dart';
import 'package:numer_app/l10n/app_localizations_en.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../news/news_fakes.dart';
import '../home_fakes.dart';
import 'face_fit_harness.dart';

const _long = NewsFaceItem(
  id: 'a',
  title:
      'Registration for the spring semester opens on Monday for everybody '
      'in their third year and above',
  body:
      'Check your holds before the week starts and speak with your adviser '
      'if a course you need is full or not offered in the spring',
  meta: 'Pinned, posted yesterday',
  shortMeta: 'Pinned',
);

void main() {
  late SharedPreferences prefs;
  late NewsReadStore store;
  final openedInModule = <String>[];

  setUp(() async {
    await initializeDateFormatting();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    store = NewsReadStore(prefs);
    openedInModule.clear();
  });

  Future<void> pump(
    WidgetTester tester,
    FakeFeed feed, {
    HomeWidgetSize size = HomeWidgetSize.medium,
    bool reduceMotion = false,
  }) => pumpFace(
    tester,
    NewsFace(
      size: size,
      openInModule: (_, item) {
        openedInModule.add(item.id);
        return true;
      },
    ),
    reduceMotion: reduceMotion,
    providers: [
      ChangeNotifierProvider<FeedRepository>.value(value: feed),
      ChangeNotifierProvider<NewsReadStore>.value(value: store),
      ChangeNotifierProvider<AuthController>(create: (_) => FakeAuth()),
    ],
  );

  testFaceFits('news', (size) => NewsFaceExample(size: size));
  testFaceFits(
    'long news',
    (size) => NewsFaceView(
      size: size,
      data: const NewsFaceData(status: NewsFaceStatus.unread, unread: [_long]),
    ),
  );

  test('the line under a title names the day or the start', () {
    final now = DateTime(2026, 11, 28, 1);
    NewsFaceItem face(FeedItem item) =>
        NewsFaceItem.of(AppLocalizationsEn(), item, now);
    expect(face(announcement('a')).meta, 'Posted yesterday');
    expect(face(announcement('a', pinned: true)).shortMeta, 'Pinned');
    expect(face(event('e')).meta, 'Event, Sat 12 Dec, 18:00');
    expect(face(event('e')).shortMeta, 'Sat 12 Dec, 18:00');
  });

  testWidgets('done moves to the next one and is remembered', (tester) async {
    final feed = FakeFeed(
      items: [announcement('First'), announcement('Second')],
      fetchedAt: DateTime.now(),
    );
    await pump(tester, feed);
    expect(find.text('2 new'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
    expect(NewsReadStore(prefs).read('u1'), {'First'});

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('All caught up'), findsOneWidget);
    expect(feed.forced, isEmpty);
  });

  testWidgets('an opened event goes to its module and counts as read', (
    tester,
  ) async {
    await pump(
      tester,
      FakeFeed(items: [event('Concert')], fetchedAt: DateTime.now()),
    );
    await tester.tap(find.text('Concert'));
    await tester.pumpAndSettle();
    expect(openedInModule, ['Concert']);
    expect(store.read('u1'), {'Concert'});
  });

  testWidgets('the tile and see all open every news', (tester) async {
    await pump(
      tester,
      FakeFeed(items: [announcement('First')], fetchedAt: DateTime.now()),
      size: HomeWidgetSize.large,
    );
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();
    expect(find.byType(NewsScreen), findsOneWidget);
  });

  testWidgets('each state of the feed has its own text', (tester) async {
    final feed = FakeFeed();
    await pump(tester, feed);
    expect(find.text('News'), findsOneWidget);
    expect(find.text('No news yet.'), findsNothing);

    feed.answer([], failed: true);
    await tester.pump();
    expect(find.text('Could not load news.'), findsOneWidget);

    feed.answer([]);
    await tester.pump();
    expect(find.text('No news yet.'), findsOneWidget);

    feed.answer([announcement('First')]);
    feed.answer([], failed: true);
    await tester.pump();
    expect(find.text('First'), findsOneWidget);
    expect(find.text('Updated 1 min ago'), findsOneWidget);
  });

  testWidgets('with reduce motion the next one is there at once', (
    tester,
  ) async {
    await pump(
      tester,
      FakeFeed(
        items: [announcement('First'), announcement('Second')],
        fetchedAt: DateTime.now(),
      ),
      reduceMotion: true,
    );
    await tester.tap(find.text('Done'));
    await tester.pump();
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  test('read marks are per account and leave with their news', () async {
    await store.markRead('u1', 'a', feedIds: ['a', 'b']);
    await store.markRead('u1', 'b', feedIds: ['b', 'c']);
    expect(store.read('u1'), {'b'});
    expect(store.read('u2'), isEmpty);
  });

  testWidgets('readers hear what the tile opens, and only once', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final size in faceSizes) {
      await pump(
        tester,
        FakeFeed(items: [announcement('First')], fetchedAt: DateTime.now()),
        size: size,
      );
      final button = find.semantics.byPredicate(
        (node) =>
            node.label == 'See all' &&
            node.getSemanticsData().hasAction(SemanticsAction.tap),
      );
      expect(button, findsOne, reason: '$size');
      expect(
        find.semantics.byPredicate(
          (node) =>
              node.label.isEmpty &&
              node.getSemanticsData().hasAction(SemanticsAction.tap),
        ),
        findsNothing,
        reason: '$size',
      );
      expect(find.semantics.byLabel(RegExp('First')), findsWidgets);
    }
    semantics.dispose();
  });

  testWidgets('today becomes yesterday at midnight', (tester) async {
    final start = tester.binding.clock.now();
    DateTime now() => DateTime(
      2026,
      11,
      27,
      23,
      50,
    ).add(tester.binding.clock.now().difference(start));
    await pumpFace(
      tester,
      NewsFace(
        size: HomeWidgetSize.medium,
        openInModule: (_, _) => true,
        clock: now,
      ),
      providers: [
        ChangeNotifierProvider<FeedRepository>.value(
          value: FakeFeed(items: [announcement('a')], fetchedAt: now()),
        ),
        ChangeNotifierProvider<NewsReadStore>.value(value: store),
        ChangeNotifierProvider<AuthController>(create: (_) => FakeAuth()),
      ],
    );
    expect(find.text('Posted today'), findsOneWidget);
    await tester.pump(const Duration(minutes: 11));
    await tester.pump();
    expect(find.text('Posted yesterday'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
