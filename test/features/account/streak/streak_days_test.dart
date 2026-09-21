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
    await days.remember('u1', today, 7);
    expect(days.wasShown('u1', DateTime(2026, 12, 26, 23)), isTrue);
    expect(days.wasShown('u1', DateTime(2026, 12, 27)), isFalse);
    expect(days.wasShown('u2', today), isFalse);
    expect(days.lastCount('u1'), 7);
    expect(days.lastCount('u2'), isNull);
  });

  StreakStory story(int count, int? before) => StreakStory(
    count: count,
    before: before,
    hasToday: true,
    isCovered: false,
  );

  test('a new level takes longer than a usual day', () {
    expect(story(7, 6).isLevelUp, isTrue);
    expect(story(8, 7).isLevelUp, isFalse);
    expect(story(7, 6).end, greaterThan(story(8, 7).end));
  });

  test('the number turns over from the one shown last', () {
    expect(story(9, 5).before, 5);
    // a streak that was lost starts again
    expect(story(2, 40).before, 1);
    expect(story(2, null).before, 1);
  });
}
