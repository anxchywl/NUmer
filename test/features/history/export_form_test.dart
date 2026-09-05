import 'package:flutter/material.dart';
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
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(body: ExportForm(onBack: () {})),
        ),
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
}
