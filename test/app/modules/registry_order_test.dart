import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/modules/module_registry.dart';

void main() {
  test('modules are registered in row order', () {
    expect(moduleRegistry.map((d) => d.id), [
      'events',
      'muto',
      'clavis',
      'rooms',
      'schedule',
    ]);
  });
}
