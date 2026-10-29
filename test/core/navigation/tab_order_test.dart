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

  test('a module waits among the hidden until it is chosen', () async {
    const available = [..._four, 'module:events', 'module:muto'];
    expect(order.shown(available), _four);

    await order.set(['study', 'home', 'groups'], ['habits']);
    expect(order.shown(available), ['study', 'home', 'groups']);

    await order.set(
      ['study', 'module:events', 'home'],
      ['habits', 'groups', 'module:muto'],
    );
    expect(order.shown(available), ['study', 'module:events', 'home']);
  });

  test('a choice is kept for the next start', () async {
    await order.set(['study', 'home', 'groups', 'campus'], ['habits']);
    final next = TabOrder(prefs);
    expect(next.arranged(_five), [
      'study',
      'home',
      'groups',
      'campus',
      'habits',
    ]);
    expect(next.shown(_five), ['study', 'home', 'groups', 'campus']);
  });

  test('fewer than three or more than five are not kept', () async {
    await order.set(['home', 'study'], ['habits', 'groups', 'campus']);
    await order.set([..._five, 'events'], const []);
    expect(order.shown(_five), _five);
  });

  test('a sixth tab waits until there is room', () async {
    const six = [..._five, 'events'];
    expect(order.shown(six), _five);
    await order.set(
      ['habits', 'study', 'groups', 'campus'],
      ['home', 'events'],
    );
    expect(order.shown(six), ['habits', 'study', 'groups', 'campus']);
    await order.set(
      ['events', 'habits', 'study', 'groups', 'campus'],
      ['home'],
    );
    expect(order.shown(six).first, 'events');
  });

  test(
    'a tab that goes away leaves three and comes back to its place',
    () async {
      await order.set(['campus', 'study', 'groups'], ['home', 'habits']);
      expect(order.shown(_four), ['study', 'groups', 'home']);

      await order.set(['groups', 'study', 'home'], ['habits']);
      expect(order.shown(_five), ['campus', 'groups', 'study', 'home']);
    },
  );
}
