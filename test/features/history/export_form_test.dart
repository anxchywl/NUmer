import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/history/history.dart';
import 'package:numer_app/shared/widgets/step_button.dart';
import 'package:provider/provider.dart';

import '../../shared/sheet_focus_harness.dart';
import '../../time_zones/session_storage.dart';
import '../home/home_fakes.dart';

void main() {
  useSessionStorage();

  testWidgets('a month without sessions cannot be exported', (tester) async {
    await openSheet(
      tester,
      (context) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => Scaffold(body: ExportForm())),
      ),
      providers: [ChangeNotifierProvider<AppState>(create: (_) => FakeState())],
    );

    expect(find.text('No sessions found'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Export'))
          .onPressed,
      isNull,
    );
    final months = tester.widgetList<StepButton>(find.byType(StepButton));
    expect(months.first.onTap, isNotNull);
    expect(months.last.onTap, isNull);
  });

  testWidgets('two exports in a row point the share menu at the button', (
    tester,
  ) async {
    final shared = <Map<Object?, Object?>>[];
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      shared.add(call.arguments as Map<Object?, Object?>);
      return '';
    });
    final now = DateTime.now();
    await tester.runAsync(() => study(DateTime(now.year, now.month)));
    await openSheet(
      tester,
      (context) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => Scaffold(body: ExportForm())),
      ),
      providers: [ChangeNotifierProvider<AppState>(create: (_) => FakeState())],
    );
    Future<void> press(String label) async {
      await tester.tap(find.widgetWithText(FilledButton, label));
      for (var turn = 0; turn < 20; turn++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump(const Duration(milliseconds: 40));
      }
    }

    await press('Export');
    await press('Share file');
    // another choice is written again at once
    await tester.tap(find.text('All courses'));
    await tester.pump();
    await press('Export');

    expect(shared, hasLength(3));
    final button = tester.getRect(find.byType(FilledButton));
    for (final call in shared) {
      expect(call['originX'], button.left);
      expect(call['originY'], button.top);
      expect(call['originWidth'], button.width);
      expect(call['originHeight'], button.height);
    }
  });
}
