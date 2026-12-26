import 'dart:math';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/monster/data/monster_kind.dart';
import 'package:numer_app/features/account/monster/data/monster_signs.dart';
import 'package:numer_app/features/account/monster/data/monster_types.dart';
import 'package:numer_app/features/account/monster/monster_frame.dart';
import 'package:numer_app/features/account/monster/monster_head.dart';
import 'package:numer_app/features/account/monster/monster_markup_builder.dart';
import 'package:numer_app/features/account/monster/monster_traits.dart';
import 'package:numer_app/features/account/monster/scene/monster_painter.dart';
import 'package:numer_app/features/account/monster/scene/monster_scene.dart';
import 'package:numer_app/features/account/monster/scene/scene_reader.dart';
import 'package:numer_app/features/account/monster/scene/svg_path.dart';

void _paint(MonsterDrawing drawing, double seconds) {
  final recorder = PictureRecorder();
  drawing.paint(Canvas(recorder), seconds);
  recorder.endRecording().dispose();
}

void main() {
  testWidgets('any character can be drawn, still and at any moment', (
    tester,
  ) async {
    final random = Random(11);
    for (var i = 0; i < 400; i++) {
      final number = nextMonster(null, random);
      for (final isLive in [false, true]) {
        final drawing = MonsterDrawing(
          readMonster(MonsterTraits(number), isLive: isLive),
          const TextStyle(fontSize: 1),
        );
        _paint(drawing, isLive ? random.nextDouble() * 40 : 0);
        drawing.dispose();
      }
    }
  });

  testWidgets('the words of every sign fit its board', (tester) async {
    for (final (words, room) in [
      for (final words in monsterSigns) (words, 44.0),
      for (final own in monsterSignsOf.values)
        for (final words in own) (words, 44.0),
      for (final (first, second) in monsterCharges) ...[
        (first, 56.0),
        (second, 56.0),
      ],
    ]) {
      final text = fitWords(
        SceneText(
          text: words,
          at: Offset.zero,
          size: 23,
          color: const Color(0xFF000000),
          room: room,
        ),
        const TextStyle(fontSize: 1),
      );
      expect(text.width, lessThanOrEqualTo(room + 1), reason: words);
      text.dispose();
    }
  });

  test('no head stands out above the brim of its hat', () {
    final random = Random(7);
    var worn = 0;
    for (var i = 0; i < 3000; i++) {
      final traits = MonsterTraits(nextMonster(null, random));
      final hat = traits.worn;
      if (hat?.brim == null || hat!.isPerched) continue;
      worn++;
      final frame = MonsterFrame(traits, isLive: false);
      final head = drawHead(frame);
      final y = double.parse(
        RegExp(r'translate\(100 ([\d.]+)\)').firstMatch(head.crown)!.group(1)!,
      );
      final top = SvgPath.parse(frame.body).build().getBounds().top;
      expect(top, greaterThanOrEqualTo(y - 1.2), reason: '${traits.number}');
    }
    expect(worn, greaterThan(100));
  });

  test('every face has lens positions and room above the collar', () {
    for (var kind = 0; kind < 96; kind++) {
      for (final mood in [0, 1]) {
        final traits = MonsterTraits(kind * 10 + mood);
        final frame = MonsterFrame(traits, isLive: false);
        expect(
          frame.lenses,
          hasLength(traits.kind.eyes == MonsterEyes.single ? 1 : 2),
          reason: 'kind $kind, mood $mood',
        );
        expect(
          frame.neckY,
          greaterThanOrEqualTo(frame.lipY + 20 * frame.mouthSize),
          reason: 'kind $kind',
        );
      }
    }
  });

  test('arms leave the body below a scarf', () {
    final random = Random(3);
    var worn = 0;
    for (var i = 0; i < 2000; i++) {
      final frame = MonsterFrame(
        MonsterTraits(nextMonster(null, random)),
        isLive: false,
      );
      if (!frame.hasScarf) continue;
      worn++;
      expect(frame.shoulderY, greaterThan(frame.kind.neckY + 20));
    }
    expect(worn, greaterThan(20));
  });

  test('a necklace sits above the arms and ends behind the neck', () {
    final random = Random(5);
    var worn = 0;
    for (var i = 0; i < 2000; i++) {
      final traits = MonsterTraits(nextMonster(null, random));
      final frame = MonsterFrame(traits, isLive: false);
      if (!frame.hasNecklace) continue;
      worn++;
      expect(frame.shoulderY - 10, greaterThan(frame.necklaceY));
      expect(
        buildMonster(traits, isLive: false).figure,
        contains('</g><g clip-path="url(#b)">'),
      );
    }
    expect(worn, greaterThan(20));
  });

  test('a wig is as wide as the head and only big ears show beside it', () {
    final random = Random(7);
    var worn = 0;
    for (var i = 0; i < 4000; i++) {
      final traits = MonsterTraits(nextMonster(null, random));
      final hair = traits.legend?.hair;
      if (hair == null || hair.fall == 0) continue;
      worn++;
      final frame = MonsterFrame(traits, isLive: false);
      final back = drawHead(frame).back;
      expect(traits.legend!.back, isNotEmpty);
      if (traits.kind.back.isNotEmpty) {
        expect(back.contains(traits.kind.back), traits.kind.hasBigEars);
      }
    }
    expect(worn, greaterThan(20));
  });

  test('signs of their own belong to a type that exists', () {
    expect(
      monsterTypes.map((type) => type.id),
      containsAll(monsterSignsOf.keys),
    );
  });

  test('short path commands follow the last point', () {
    final path = SvgPath.parse('M10 10h20v10H10z').build();
    expect(path.getBounds(), const Rect.fromLTRB(10, 10, 30, 20));
    expect(
      SvgPath.parse('M0 0q5-10 10 0t10 0').build().getBounds().right,
      closeTo(20, .01),
    );
  });

  test('two paths of one build mix into the one between', () {
    final half = SvgPath.lerp(
      SvgPath.parse('M0 0L10 0'),
      SvgPath.parse('M0 0L20 10'),
      .5,
    );
    expect(half.build().getBounds(), const Rect.fromLTRB(0, 0, 15, 5));
  });

  test('a dash with a total length covers its share of the line', () {
    final line = SvgPath.parse('M0 0H50').build();
    final part = dashed(line, const [46, 200], totalLength: 100);
    expect(part.getBounds().width, closeTo(23, .01));
  });
}
