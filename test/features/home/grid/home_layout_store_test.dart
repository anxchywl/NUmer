import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/grid/home_layout_store.dart';
import 'package:numer_app/features/home/grid/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<HomeLayoutStore> _store([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return HomeLayoutStore(await SharedPreferences.getInstance());
}

void main() {
  test('starts with the default tiles', () async {
    final store = await _store();
    expect(store.tiles('a').map((t) => t.kind), [
      HomeWidgetKind.today,
      HomeWidgetKind.habits,
      HomeWidgetKind.upcoming,
      HomeWidgetKind.week,
    ]);
  });

  test('changes survive a restart and stay with their account', () async {
    final store = await _store();
    final added = store.add('a', HomeWidgetKind.gpa, HomeWidgetSize.large);
    await store.remove('a', 1);
    await store.resize('a', 2, HomeWidgetSize.medium);
    await store.reorder('a', [added.id, 2, 3, 4]);

    final again = HomeLayoutStore(await SharedPreferences.getInstance());
    expect(again.tiles('a'), store.tiles('a'));
    expect(again.tiles('a').first, added);
    expect(again.tiles('b').length, 4);
    expect(again.tiles('b').first.kind, HomeWidgetKind.today);
  });

  test('an order that misses a tile is refused', () async {
    final store = await _store();
    final before = store.tiles('a');
    await store.reorder('a', [1, 2, 3]);
    await store.reorder('a', [1, 1, 2, 3]);
    expect(store.tiles('a'), before);
  });

  test('an empty home stays empty', () async {
    final store = await _store();
    for (final tile in store.tiles('a')) {
      await store.remove('a', tile.id);
    }
    final again = HomeLayoutStore(await SharedPreferences.getInstance());
    expect(again.tiles('a'), isEmpty);
  });

  test('broken data falls back and unknown kinds are skipped', () async {
    final store = await _store({
      'home_layout_v1_a': 'nope',
      'home_layout_v1_b':
          '[{"id":1,"kind":"market","size":"small"},'
          '{"id":2,"kind":"gpa","size":"small"}]',
      'home_layout_v1_c': '[{"id":"x","kind":"gpa","size":"small"}]',
    });
    expect(store.tiles('a').length, 4);
    expect(store.tiles('b').single.kind, HomeWidgetKind.gpa);
    expect(store.tiles('c').length, 4);
  });

  test('a repeated id gets one of its own', () async {
    final store = await _store({
      'home_layout_v1_a':
          '[{"id":1,"kind":"today","size":"small"},'
          '{"id":1,"kind":"habits","size":"small"},'
          '{"id":2,"kind":"week","size":"medium"}]',
    });
    expect(store.tiles('a').map((tile) => tile.id), [1, 3, 2]);
    expect(store.tiles('a').map((tile) => tile.kind.name), [
      'today',
      'habits',
      'week',
    ]);
    expect(store.add('a', HomeWidgetKind.news, HomeWidgetSize.small).id, 4);
  });

  test('the tour is remembered per account', () async {
    final store = await _store();
    await store.finishTour('a');
    expect(store.isTourDone('a'), isTrue);
    expect(store.isTourDone('b'), isFalse);
  });

  test('a planned tour is due until it is finished', () async {
    final store = await _store();
    expect(store.isTourDue('a'), isFalse);
    await store.planTour('a');
    final again = HomeLayoutStore(await SharedPreferences.getInstance());
    expect(again.isTourDue('a'), isTrue);
    expect(again.isTourDue('b'), isFalse);
    await again.finishTour('a');
    expect(again.isTourDue('a'), isFalse);
    await again.planTour('a');
    expect(again.isTourDue('a'), isFalse);
  });
}
