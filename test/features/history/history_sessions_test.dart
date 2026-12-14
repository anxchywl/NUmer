import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/storage.dart';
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
    await pumpStudy(tester, _state(), historyPage);

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('1 h 10 min'), findsOneWidget);
    // the day and its only session
    expect(find.text('45 min'), findsNWidgets(2));
    expect(
      [
        for (final row in tester.widgetList<SessionRow>(
          find.byType(SessionRow),
        ))
          (row.title, row.details),
      ],
      [('Biology', '10:10'), ('Algebra', '08:10'), ('Algebra', '13:10')],
    );
  });

  testWidgets('a saved session appears and a deleted one goes', (tester) async {
    await pumpStudy(tester, _state(), historyPage);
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

  testWidgets('a session of a missing course is still listed', (tester) async {
    await addStudy(tester, 'gone', daysAgo(1));
    await pumpStudy(tester, _state(), historyPage);

    expect(find.text('Course'), findsOneWidget);
  });
}
