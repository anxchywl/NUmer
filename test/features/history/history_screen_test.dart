import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage.dart';
import 'package:numer_app/features/history/history.dart';

import '../../time_zones/session_storage.dart';
import '../study/study_fakes.dart';

StudyState _state() => StudyState(
  courses: [
    studyCourse('a', name: 'Algebra'),
    studyCourse('b', name: 'Biology'),
  ],
);

void main() {
  useSessionStorage();

  testWidgets('days are headed by their total, newest first', (tester) async {
    await addStudy(tester, 'a', daysAgo(0, 8), minutes: 20);
    await addStudy(tester, 'b', daysAgo(0, 10), minutes: 50);
    await addStudy(tester, 'a', daysAgo(1), minutes: 45);
    await pumpStudy(tester, _state(), const HistoryScreen());

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('1 h 10 min'), findsOneWidget);
    // the day and its only session
    expect(find.text('45 min'), findsNWidgets(2));
    expect(
      [
        for (final row in tester.widgetList<SessionRow>(
          find.byType(SessionRow),
        ))
          (row.title, row.details.first),
      ],
      [('Biology', '10:10'), ('Algebra', '08:10'), ('Algebra', '13:10')],
    );
  });

  testWidgets('a saved session appears and a deleted one goes', (tester) async {
    await pumpStudy(tester, _state(), const HistoryScreen());
    expect(find.text('No sessions yet'), findsOneWidget);

    final start = daysAgo(1);
    final end = start.add(const Duration(minutes: 30));
    final id = await tester.runAsync(
      () => Storage.addSession(courseId: 'a', startLocal: start, endLocal: end),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SessionRow), findsOneWidget);

    await tester.runAsync(
      () => Storage.deleteSession(
        id!,
        courseId: 'a',
        startUtc: start.toUtc(),
        endUtc: end.toUtc(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SessionRow), findsNothing);
  });

  testWidgets('a day and a course filter the sessions', (tester) async {
    await addStudy(tester, 'a', daysAgo(1));
    await addStudy(tester, 'b', daysAgo(1, 15));
    await addStudy(tester, 'a', daysAgo(2));
    await pumpStudy(
      tester,
      _state(),
      HistoryScreen(
        startLocal: daysAgo(1, 0, 0),
        endLocal: daysAgo(0, 0, 0),
        courseId: 'a',
      ),
    );

    expect(find.byType(SessionRow), findsOneWidget);
    expect(find.textContaining(', Algebra'), findsOneWidget);
  });

  testWidgets('a session of a missing course is still listed', (tester) async {
    await addStudy(tester, 'gone', daysAgo(1));
    await pumpStudy(tester, _state(), const HistoryScreen());

    expect(find.text('Course'), findsOneWidget);
  });

  testWidgets('time is added from the bar', (tester) async {
    await pumpStudy(tester, _state(), const HistoryScreen());

    await tester.tap(find.byTooltip('Add time'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
  });
}
