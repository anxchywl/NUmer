import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/account/widgets/streak/streak_level.dart';
import 'package:numer_app/features/account/widgets/streak/streak_scene.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('a level starts on its day', () {
    expect(streakLevelOf(0), 0);
    expect(streakLevelOf(1), 1);
    expect(streakLevelOf(2), 1);
    expect(streakLevelOf(3), 2);
    expect(streakLevelOf(99), 6);
    expect(streakLevelOf(1000), streakLevels.length);
  });

  test('each account remembers its own day', () async {
    SharedPreferences.setMockInitialValues({});
    final days = StreakDays(await SharedPreferences.getInstance());
    final today = DateTime(2026, 12, 26, 9);
    await days.remember('u1', today);
    expect(days.wasShown('u1', DateTime(2026, 12, 26, 23)), isTrue);
    expect(days.wasShown('u1', DateTime(2026, 12, 27)), isFalse);
    expect(days.wasShown('u2', today), isFalse);
    await days.remember('u1', DateTime(2026, 12, 27));
    expect(days.wasShown('u1', today), isTrue);
  });

  StreakStory story(int count) => StreakStory(count: count, isCovered: false);

  test('a new level takes longer than a usual day', () {
    expect(story(7).isLevelUp, isTrue);
    expect(story(8).isLevelUp, isFalse);
    expect(story(7).end, greaterThan(story(8).end));
  });

  test('the number turns over from the preceding day of the streak', () {
    expect(story(9).before, 8);
    expect(story(1).before, 0);
  });
}
