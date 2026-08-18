import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/entities.dart';
import 'package:numer_app/features/home/header/studied_today.dart';

class _Session implements LocalSession {
  _Session(DateTime at) : startUtcMs = at.millisecondsSinceEpoch;

  @override
  final int startUtcMs;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('a day counts from local midnight to midnight', () {
    bool studied(DateTime start) =>
        hasStudiedOn([_Session(start)], DateTime(2026, 3, 10));
    expect(studied(DateTime(2026, 3, 10)), isTrue);
    expect(studied(DateTime(2026, 3, 10, 23, 59)), isTrue);
    expect(studied(DateTime(2026, 3, 9, 23, 59)), isFalse);
    expect(studied(DateTime(2026, 3, 11)), isFalse);
  });
}
