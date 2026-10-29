import 'package:flutter/widgets.dart' show AssetImage;
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/home/faces/market/market_card.dart';
import 'package:numer_app/features/home/faces/market/market_face.dart';
import 'package:numer_app/features/home/faces/market/market_face_view.dart';
import 'package:numer_app/features/home/faces/market/market_photo.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';
import 'package:numer_app/features/muto/muto.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../muto/market_fakes.dart';
import '../home_fakes.dart';
import 'face_fit_harness.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  late FakeMarket market;
  late List<String?> opened;

  Future<void> pump(
    WidgetTester tester, {
    HomeWidgetSize size = HomeWidgetSize.medium,
    bool reduceMotion = false,
  }) async {
    opened = [];
    final deck = await marketDeck(market);
    await pumpFace(
      tester,
      MarketFace(size: size, onOpen: (_, id) => opened.add(id)),
      reduceMotion: reduceMotion,
      providers: [
        ChangeNotifierProvider<AuthController>(create: (_) => FakeAuth()),
        ChangeNotifierProvider<MarketDeck>.value(value: deck),
      ],
    );
    await tester.pumpAndSettle();
  }

  testWidgets('right saves, left is not interesting, the rest follows', (
    tester,
  ) async {
    market = FakeMarket([
      ['a', 'b', 'c'],
    ]);
    await pump(tester);
    expect(find.text('Saved 0'), findsOneWidget);
    expect(find.text('Not interested 0'), findsOneWidget);

    await tester.drag(find.text('Item a'), const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(market.kept, ['a']);
    expect(find.text('Saved 1'), findsOneWidget);

    await tester.drag(find.text('Item b'), const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(find.text('Not interested 1'), findsOneWidget);
    expect(find.byType(MarketCard), findsOneWidget);

    // not far enough
    await tester.drag(find.text('Item c'), const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(find.text('Item c'), findsOneWidget);
    expect(opened, isEmpty);

    await tester.tap(find.text('Item c'));
    await tester.pumpAndSettle();
    expect(opened, ['c']);
    await tester.drag(find.text('Item c'), const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(find.text('All caught up'), findsOneWidget);
    await tester.tap(find.text('All caught up'));
    expect(opened, ['c', null]);
  });

  testWidgets('every row of the large one answers on its own', (tester) async {
    market = FakeMarket([
      ['a', 'b', 'c', 'd', 'e'],
    ]);
    await pump(tester, size: HomeWidgetSize.large, reduceMotion: true);
    expect(find.byType(MarketCard), findsNWidgets(4));
    await tester.drag(find.text('Item b'), const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(market.kept, ['b']);
    await tester.tap(find.text('Item d'));
    expect(opened, ['d']);
  });

  testWidgets('only the large one shows photos', (tester) async {
    market = FakeMarket([
      ['a', 'b'],
    ])..photo = const AssetImage('missing.png');
    await pump(tester);
    expect(find.byType(MarketPhoto), findsNothing);
    await pump(tester, size: HomeWidgetSize.large);
    expect(find.byType(MarketPhoto), findsNWidgets(2));
    // a photo that cannot be read leaves the card as it is
    expect(tester.takeException(), isNull);
    expect(find.text('Item a'), findsOneWidget);
  });

  testWidgets('the small one has no counts, offline says so', (tester) async {
    market = FakeMarket([
      ['a'],
    ])..isOffline = true;
    await pump(tester, size: HomeWidgetSize.small);
    expect(find.text('No connection'), findsOneWidget);
    expect(find.textContaining('Saved'), findsNothing);
  });

  testFaceFits('the market example', (size) => MarketFaceExample(size: size));
  testFaceFits(
    'a market with long names',
    (size) => MarketFaceView(
      size: size,
      data: MarketFaceData(
        offers: [
          for (final id in ['a' * 60, 'long ' * 14, 'c', 'd'])
            offer(id, 50000000),
        ],
        saved: 1234,
        passed: 500,
      ),
    ),
  );
  testFaceFits(
    'an empty market',
    (size) => MarketFaceView(
      size: size,
      data: const MarketFaceData(offers: []),
    ),
  );
}
