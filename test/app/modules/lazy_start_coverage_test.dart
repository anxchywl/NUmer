import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/modules/module_registry.dart';

void main() {
  for (final module in moduleRegistry) {
    final id = module.id;
    test('$id has a lazy-start test', () {
      final path = 'test/features/$id/${id}_lazy_start_test.dart';
      expect(File(path).existsSync(), isTrue, reason: 'Missing $path');
    });
  }
}
