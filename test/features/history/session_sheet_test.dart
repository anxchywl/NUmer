import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../time_zones/session_storage.dart';
import '../study/study_fakes.dart';

Future<StudyState> _open(WidgetTester tester) async {
  await addStudy(tester, 'a', daysAgo(1));
  final state = StudyState(courses: [studyCourse('a', name: 'Algebra')]);
  await pumpStudy(tester, state, historyPage);
  await tester.tap(find.text('Algebra'));
  await tester.pumpAndSettle();
  return state;
}

void main() {
  useSessionStorage();

  testWidgets('the sheet shows when a session began and ended', (tester) async {
    for (final (language, span) in [
      ('en', '13:10 to 13:40'),
      ('ru', 'с 13:10 до 13:40'),
      ('kk', '13:10 - 13:40'),
    ]) {
      await tester.pumpWidget(const SizedBox());
      if (language == 'en') await addStudy(tester, 'a', daysAgo(1));
      await pumpStudy(
        tester,
        StudyState(courses: [studyCourse('a', name: 'Algebra')]),
        historyPage,
        language: language,
      );
      expect(find.textContaining('13:40'), findsNothing);
      await tester.tap(find.text('Algebra'));
      await tester.pumpAndSettle();
      expect(find.textContaining(span), findsOneWidget);
    }
  });

  testWidgets('there is nothing to do but delete', (tester) async {
    await _open(tester);

    expect(find.text('Algebra'), findsNWidgets(2));
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.text('Delete session'), findsOneWidget);
  });

  testWidgets('deleting asks first', (tester) async {
    final state = await _open(tester);

    await tester.tap(find.text('Delete session'));
    await tester.pumpAndSettle();
    expect(state.deletedSessions, isEmpty);
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(state.deletedSessions, hasLength(1));
  });
}
