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

  test('you are listed even before the server knows you', () {
    final data = _data([member('a', 10)]);
    expect((data.you.rank, data.you.seconds), (2, 0));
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
}
