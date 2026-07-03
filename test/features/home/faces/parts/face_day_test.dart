import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/faces/parts/face_day.dart';

DateTime _now = DateTime(2026, 12, 3, 23, 59);

class _Probe extends StatefulWidget {
  const _Probe(this.onDay);

  final VoidCallback onDay;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> with FaceDay {
  @override
  DateTime Function() get clock =>
      () => _now;

  @override
  void onNewDay() => widget.onDay();

  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  testWidgets('tells about midnight while open and after a sleep', (
    tester,
  ) async {
    var days = 0;
    _now = DateTime(2026, 12, 3, 23, 59);
    await tester.pumpWidget(_Probe(() => days++));
    _now = DateTime(2026, 12, 4);
    await tester.pump(const Duration(minutes: 1));
    expect(days, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(days, 1);

    _now = DateTime(2026, 12, 6, 9);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(days, 2);
  });
}
