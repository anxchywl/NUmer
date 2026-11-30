import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/features/home/faces/group/group_face_data.dart';
import 'package:numer_app/features/home/faces/group/group_text.dart';
import 'package:numer_app/l10n/app_localizations_en.dart';
import 'package:numer_app/l10n/app_localizations_kk.dart';

import 'group_fakes.dart';

GroupFaceData _data(List<MemberStudyData> members) => GroupFaceData.of(
  name: 'G',
  stats: statistics(members),
  uid: 'me',
  now: DateTime(2026, 12, 4, 9),
);

void main() {
  final en = AppLocalizationsEn();

  test('the gap is to the leader, or to the next one when you lead', () {
    expect(
      gapText(en, _data([member('Aruzhan', 490), member('me', 400)])),
      '1 h 30 min behind Aruzhan',
    );
    expect(
      gapText(en, _data([member('me', 60), member('Madi', 15)])),
      '45 min ahead of Madi',
    );
    expect(
      gapText(en, _data([member('me', 60), member('Madi', 60)])),
      'Level with Madi',
    );
    expect(gapText(en, _data([member('me', 60)])), 'Only you so far');
  });

  test('you rank by your own time until the server knows you', () {
    GroupFaceData data(List<MemberStudyData> members) => GroupFaceData.of(
      name: 'Calc',
      stats: statistics(members),
      uid: 'me',
      now: DateTime(2026, 12, 4),
      ownSeconds: 20 * 60,
    );
    expect(_data([member('a', 10)]).you.rank, 2);

    final unlisted = data([member('a', 30), member('b', 10)]);
    expect((unlisted.you.rank, unlisted.you.minutes), (2, 20));
    expect(unlisted.mates.map((mate) => mate.id), ['a', 'me', 'b']);

    final listed = data([member('a', 30), member('me', 0)]);
    expect((listed.you.rank, listed.you.minutes), (2, 0));
  });

  test('below a full list you have no place', () {
    final data = _data([for (var i = 0; i < 100; i++) member('m$i', 200 - i)]);
    expect(data.you.rank, isNull);
    expect(data.mates.last.isYou, isTrue);
    expect(data.row.last.isYou, isTrue);
    expect(data.below.any((mate) => mate.isYou), isTrue);
    expect(data.rival!.id, 'm0');
    expect(mateLabel(en, data.you), 'You, 0 min');
  });

  test('you and one quiet member are kept in view below the podium', () {
    final data = _data([
      for (final id in ['a', 'b', 'c', 'd', 'e']) member(id, 100),
      member('me', 50),
      member('x', 0, allowsNudges: false),
      member('y', 0, lastStudyDate: '2026-12-01'),
    ]);
    expect(data.podium.map((m) => m.id), ['b', 'a', 'c']);
    expect(data.below.map((m) => m.id), ['me', 'y']);
    expect(data.nudgeable!.quietDays, 3);
    expect(data.row.map((m) => m.id), ['a', 'b', 'c', 'd', 'me']);
  });

  test('nobody who refuses nudges can be nudged', () {
    final data = _data([
      for (final id in ['a', 'b', 'me']) member(id, 100),
      member('x', 0, allowsNudges: false),
      member('y', 0, canReceiveNudges: false),
    ]);
    expect(data.nudgeable, isNull);
    expect(data.below.map((m) => m.id), ['x', 'y']);
  });

  test('ordinals follow each language', () {
    expect([1, 2, 3, 4, 11, 12, 13, 21, 22].map((rank) => rankText(en, rank)), [
      '1st',
      '2nd',
      '3rd',
      '4th',
      '11th',
      '12th',
      '13th',
      '21st',
      '22nd',
    ]);
    final kk = AppLocalizationsKk();
    expect([1, 6, 9, 10].map((rank) => rankText(kk, rank)), [
      '1-ші',
      '6-шы',
      '9-шы',
      '10-шы',
    ]);
  });

  test('kazakh tens end the way they are said', () {
    String form(int rank) => rankForm('kk', rank);
    expect([20, 30, 40, 60, 90].map(form), everyElement('many'));
    expect([50, 70, 80, 100].map(form), everyElement('other'));
  });

  // the function sends these words and no code of its own
  test('every reason the server gives for a refusal is still its own', () {
    final source = File(
      'functions/src/nudges/send_nudge.ts',
    ).readAsStringSync();
    for (final (words, result) in [
      ('Daily nudge limit reached.', NudgeResult.dailyLimit),
      ('This member has disabled nudges.', NudgeResult.disabled),
      ('This member cannot receive nudges right now.', NudgeResult.unreachable),
    ]) {
      expect(source, contains(words));
      expect(NudgeResult.refused(words), result);
    }
    expect(NudgeResult.refused('internal'), NudgeResult.failed);
  });
}
