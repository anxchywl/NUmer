import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/history/history.dart';

import '../../shared/sheet_focus_harness.dart';
import '../../time_zones/session_storage.dart';
import '../study/study_fakes.dart';

Future<StudyState> _open(WidgetTester tester, {bool hasNotes = true}) async {
  await addStudy(tester, 'a', daysAgo(1));
  final state = StudyState(courses: [studyCourse('a', name: 'Algebra')])
    ..quickNotesEnabled = hasNotes;
  await pumpStudy(tester, state, const HistoryScreen());
  await tester.tap(find.text('Algebra'));
  await tester.pumpAndSettle();
  return state;
}

void main() {
  useSessionStorage();

  testWidgets('typing keeps the field and done only', (tester) async {
    final state = await _open(tester);

    await typeIn(tester, find.byType(TextField));

    expect(find.text('Note'), findsNothing);
    expect(find.text('Delete session'), findsNothing);
    expectAboveKeyboard(tester, find.widgetWithText(FilledButton, 'Done'));

    await tester.enterText(find.byType(TextField), 'Chapter 4');
    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();

    expect(state.notes.values, ['Chapter 4']);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('an unchanged note is not written', (tester) async {
    final state = await _open(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();

    expect(state.notes, isEmpty);
  });

  testWidgets('deleting asks first', (tester) async {
    final state = await _open(tester);

    await tester.tap(find.text('Delete session'));
    await tester.pumpAndSettle();
    expect(state.deletedSessions, isEmpty);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(state.deletedSessions, hasLength(1));
  });

  testWidgets('without quick notes there is no field', (tester) async {
    await _open(tester, hasNotes: false);

    expect(find.byType(TextField), findsNothing);
    expect(find.text('Delete session'), findsOneWidget);
  });
}
