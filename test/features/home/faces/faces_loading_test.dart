import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/faces/face_text.dart';
import 'package:numer_app/features/home/faces/group/group_face.dart';
import 'package:numer_app/features/home/faces/group/group_face_data.dart';
import 'package:numer_app/features/home/faces/group/group_face_view.dart';
import 'package:numer_app/features/home/faces/market/market_card.dart';
import 'package:numer_app/features/home/faces/market/market_cards_skeleton.dart';
import 'package:numer_app/features/home/faces/market/market_face.dart';
import 'package:numer_app/features/home/faces/market/market_face_view.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';
import 'package:numer_app/l10n/app_localizations_en.dart';
import 'package:numer_ui/numer_ui.dart';

import 'face_fit_harness.dart';

const _market = MarketFaceData(offers: [], isLoaded: false);

void main() {
  testFaceFits(
    'a waiting group',
    (size) => GroupFaceView(size: size, data: const GroupFaceData.loading()),
  );
  testFaceFits(
    'a waiting marketplace',
    (size) => MarketFaceView(size: size, data: _market),
  );

  for (final size in faceSizes) {
    testWidgets('the name of a group stays in place, $size', (tester) async {
      await pumpFace(
        tester,
        GroupFaceView(size: size, data: const GroupFaceData.loading()),
      );
      final title = AppLocalizationsEn().homeGroupTitle;
      final waiting = tester.getRect(find.text(title));
      expect(find.byType(NumerSkeletonShape), findsWidgets);
      await tester.pump(const Duration(seconds: 1));
      await pumpFace(tester, GroupFaceExample(size: size));
      final name = tester.getRect(find.byType(FaceName).first);
      expect(name.topLeft, within(distance: 1, from: waiting.topLeft));
      expect(name.height, waiting.height);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the first card lies where its shape was, $size', (
      tester,
    ) async {
      await pumpFace(tester, MarketFaceView(size: size, data: _market));
      final boxes = find.descendant(
        of: find.byType(MarketCardsSkeleton),
        matching: find.byType(NumerSkeletonBox),
      );
      final isLarge = size == HomeWidgetSize.large;
      expect(boxes, findsNWidgets(isLarge ? 3 : 1));
      final waiting = tester.getRect(boxes.first);
      await tester.pump(const Duration(seconds: 1));
      await pumpFace(tester, MarketFaceExample(size: size));
      await tester.pump(const Duration(seconds: 1));
      final card = find.byWidgetPredicate((w) => w is MarketCard && w.isFirst);
      expect(tester.getRect(card), within(distance: 1, from: waiting));
      await tester.pumpWidget(const SizedBox());
    });
  }
}
