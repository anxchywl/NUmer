import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_theme.dart';
import 'package:numer_app/app/launch/loading_screen.dart';

const _label = 'Loading your profile';

Future<void> _pump(
  WidgetTester tester, {
  bool quiet = false,
  bool still = false,
}) => tester.pumpWidget(
  MediaQuery(
    data: MediaQueryData(disableAnimations: still),
    child: MaterialApp(
      theme: buildAppTheme(Colors.indigo, Brightness.light),
      builder: (context, _) => LoadingScreen(message: _label, quiet: quiet),
    ),
  ),
);

void main() {
  testWidgets('waits with the moving letter and says so to a screen reader', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text(_label), findsNothing);
    expect(find.bySemanticsLabel(_label), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('stands still with reduced motion', (tester) async {
    await _pump(tester, still: true);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('shows nothing under the launch picture', (tester) async {
    await _pump(tester, quiet: true);
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.bySemanticsLabel(_label), findsOneWidget);
  });
}
