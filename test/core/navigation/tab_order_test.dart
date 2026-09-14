import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/navigation/tab_order.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _five = ['home', 'habits', 'study', 'groups', 'campus'];
const _four = ['home', 'habits', 'study', 'groups'];

void main() {
  late SharedPreferences prefs;
  late TabOrder order;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    order = TabOrder(prefs);
  });

  test('without a choice every tab stands in its usual place', () {
    expect(order.shown(_five), _five);
    expect(order.shown(_four), _four);
  });

  test('a choice is kept for the next start', () async {
    await order.move(2, 0, _five);
    await order.setShown('habits', _five, false);
    final next = TabOrder(prefs);
    expect(next.arranged(_five), [
      'study',
      'home',
      'habits',
      'groups',
      'campus',
    ]);
    expect(next.shown(_five), ['study', 'home', 'groups', 'campus']);
  });

  test('three tabs always stay', () async {
    await order.setShown('home', _five, false);
    await order.setShown('campus', _five, false);
    expect(order.canChange('study', _five), isFalse);
    await order.setShown('study', _five, false);
    expect(order.shown(_five), ['habits', 'study', 'groups']);
    expect(order.canChange('home', _five), isTrue);
  });

  test('a sixth tab waits until there is room', () async {
    const six = [..._five, 'events'];
    expect(order.shown(six), _five);
    expect(order.canChange('events', six), isFalse);
    await order.setShown('home', six, false);
    expect(order.shown(six), isNot(contains('home')));
    expect(order.shown(six).length, lessThanOrEqualTo(TabOrder.max));
    expect(order.shown(six), isNot(contains('events')));
    await order.setShown('events', six, true);
    expect(order.shown(six).last, 'events');
  });

  test(
    'a tab that goes away leaves three and comes back to its place',
    () async {
      await order.move(4, 0, _five);
      await order.setShown('home', _five, false);
      await order.setShown('habits', _five, false);
      expect(order.shown(_five), ['campus', 'study', 'groups']);
      expect(order.shown(_four), ['study', 'groups', 'home']);

      await order.move(3, 2, _four);
      expect(order.shown(_five).first, 'campus');
    },
  );
}
