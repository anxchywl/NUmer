import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/rooms/block_line.dart';
import 'package:numer_app/features/rooms/room_schedule.dart';
import 'package:numer_app/features/rooms/room_schedule_source.dart';
import 'package:numer_app/features/rooms/rooms_day_grid.dart';
import 'package:numer_app/features/rooms/rooms_screen.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'rooms_fixture.dart';

// ten past twelve on campus
final _noon = DateTime.utc(2027, 1, 20, 7, 10);

Future<List<Uri>> _pump(
  WidgetTester tester, {
  RoomScheduleSource? source,
  DateTime? now,
  DateTime Function()? clock,
  Locale locale = const Locale('en'),
  double textScale = 1,
  bool opens = true,
}) async {
  tester.view.physicalSize = const Size(360, 1400);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final opened = <Uri>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: NumerTheme.build(
        seed: Colors.indigo,
        brightness: Brightness.light,
      ),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: RoomsScreen(
        source: source ?? FakeRooms(schedule()),
        now: clock ?? () => now ?? _noon,
        open: (url) async {
          opened.add(url);
          return opens;
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return opened;
}

Set<NumerStatusTone> _tone(WidgetTester tester, String text) => {
  for (final label in tester.widgetList<NumerStatusLabel>(
    find.widgetWithText(NumerStatusLabel, text),
  ))
    label.tone,
};

double _top(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dy;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('lists every room in one row, those without classes first', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('No classes until 17:00'), findsOneWidget);
    expect(find.text('No classes until 14:00'), findsOneWidget);
    expect(find.text('No more classes'), findsOneWidget);
    expect(find.text('Class until 12:50'), findsOneWidget);
    expect(find.text('40 seats, not for booking'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('3.309')).dx,
      tester.getTopLeft(find.text('3.302')).dx,
    );
    final order = ['3.309', '3.303', '3.320', '3.302', '3.308'];
    for (var i = 1; i < order.length; i++) {
      expect(
        _top(tester, order[i - 1]),
        lessThan(_top(tester, order[i])),
        reason: '${order[i - 1]} before ${order[i]}',
      );
    }
    expect(
      find.text('Only the portal shows when these are free'),
      findsOneWidget,
    );
    expect(
      find.text('From the timetable of January 20. A room may be booked.'),
      findsOneWidget,
    );
  });

  testWidgets('green and red say what the words say', (tester) async {
    await _pump(tester);
    expect(_tone(tester, 'No classes until 17:00'), {NumerStatusTone.positive});
    expect(_tone(tester, 'Class until 12:50'), {NumerStatusTone.negative});
    await tester.tap(find.text('3.302'));
    await tester.pumpAndSettle();
    expect(_tone(tester, 'No classes'), {NumerStatusTone.positive});
  });

  testWidgets('an old timetable has no colours', (tester) async {
    await _pump(
      tester,
      source: FakeRooms(schedule(checkedAt: DateTime.utc(2027, 1, 10))),
    );
    expect(_tone(tester, 'Class until 12:50'), {NumerStatusTone.neutral});
    expect(_tone(tester, 'No more classes'), {NumerStatusTone.neutral});
    await tester.tap(find.text('3.302'));
    await tester.pumpAndSettle();
    expect(_tone(tester, 'No classes'), {NumerStatusTone.neutral});
  });

  testWidgets('a screen reader hears a room with its state', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    expect(
      find.bySemanticsLabel(RegExp(r'3\.302[\s\S]*Class until 12:50')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('remembers the block', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('C3'));
    await tester.pumpAndSettle();
    expect(find.text('1009'), findsOneWidget);
    expect(find.text('3.309'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await _pump(tester);
    expect(find.text('1009'), findsOneWidget);
  });

  testWidgets('a room shows its hours left and the portal', (tester) async {
    final opened = await _pump(tester);
    await tester.tap(find.text('3.303'));
    await tester.pumpAndSettle();
    // now is ten past twelve and a class runs from 14:00 to 14:50
    expect(find.text('12:15 to 14:00'), findsOneWidget);
    expect(find.text('15:00 to 21:00'), findsOneWidget);
    expect(find.text('14:00 to 14:50'), findsNothing);
    await tester.tap(find.text('Open portal'));
    await tester.pumpAndSettle();
    expect(opened.single.host, 'my.nu.edu.kz');
  });

  testWidgets('a room outside the portal has no link', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('3.320'));
    await tester.pumpAndSettle();
    expect(find.text('12:15 to 21:00'), findsOneWidget);
    expect(find.text('Open portal'), findsNothing);
    expect(
      find.text('Students cannot book this room on the portal.'),
      findsOneWidget,
    );
  });

  testWidgets('late in the day no time is left', (tester) async {
    await _pump(tester, now: DateTime.utc(2027, 1, 20, 15, 50));
    await tester.tap(find.text('3.303'));
    await tester.pumpAndSettle();
    expect(find.text('No time without classes left'), findsOneWidget);
    expect(find.text('Open portal'), findsOneWidget);
  });

  testWidgets('a room without a timetable never claims to be quiet', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.text('3.308'));
    await tester.pumpAndSettle();
    expect(find.text('Open portal'), findsOneWidget);
    expect(find.text('No classes'), findsNothing);
  });

  testWidgets('the day view turns to another day', (tester) async {
    await _pump(tester);
    await tester.tap(find.byTooltip('Whole day'));
    await tester.pumpAndSettle();
    expect(find.byType(RoomsDayGrid), findsOneWidget);
    expect(find.text('Wednesday, January 20'), findsOneWidget);
    await tester.tap(find.byTooltip('Next day'));
    await tester.pumpAndSettle();
    expect(find.text('Thursday, January 21'), findsOneWidget);
    await tester.tap(find.byTooltip('Now'));
    await tester.pumpAndSettle();
    expect(find.byType(RoomsDayGrid), findsNothing);
  });

  testWidgets('the library opens its own site and says when it cannot', (
    tester,
  ) async {
    final opened = await _pump(tester, opens: false);
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('For a group'));
    await tester.pump();
    expect(opened.single.toString(), contains('lid=3148'));
    expect(find.text('Could not open the site. Try again.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('a break, exams and the end of the year are said', (
    tester,
  ) async {
    await _pump(tester, now: DateTime.utc(2026, 12, 27, 7));
    expect(find.text('No classes until January 11'), findsOneWidget);
    for (final name in ['3.302', '3.303', '3.309', '3.320', '3.308']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(_tone(tester, 'No classes'), {NumerStatusTone.positive});
    expect(find.byType(NumerPending), findsNothing);
    await tester.tap(find.byTooltip('Whole day'));
    await tester.pumpAndSettle();
    expect(find.text('Sunday, December 27'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await _pump(tester, now: DateTime.utc(2027, 4, 27, 7));
    final exams = find.textContaining('Exams are on');
    expect(exams, findsOneWidget);
    // campus takes no picture of an empty page
    expect(find.byType(NumerPending), findsOneWidget);
    // in the middle of what the header and the blocks leave
    final top = tester.getBottomLeft(find.byType(BlockLine)).dy;
    expect(
      tester.getCenter(exams).dy,
      moreOrLessEquals((top + 1400) / 2, epsilon: 1),
    );
    expect(find.byTooltip('Whole day'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await _pump(tester, now: DateTime.utc(2027, 6, 1, 7));
    expect(find.text('No classes now'), findsOneWidget);
    expect(find.text('3.302'), findsOneWidget);
  });

  testWidgets('classes of the term do not take rooms in its break', (
    tester,
  ) async {
    // a wednesday, 3.302 has a class at this time in the term
    await _pump(tester, now: DateTime.utc(2027, 3, 3, 7, 10));
    expect(find.text('No classes until March 9'), findsOneWidget);
    expect(find.textContaining('Class until'), findsNothing);
    await tester.tap(find.text('3.302'));
    await tester.pumpAndSettle();
    expect(find.text('12:15 to 21:00'), findsOneWidget);
    expect(find.text('Open portal'), findsOneWidget);
  });

  testWidgets('no term at all leaves the library', (tester) async {
    await _pump(
      tester,
      source: FakeRooms(
        RoomSchedule(checkedAt: _noon, terms: const [], periods: const []),
      ),
    );
    expect(find.text('For one person'), findsOneWidget);
  });

  testWidgets('a newer copy takes over, an old one warns', (tester) async {
    final old = schedule(checkedAt: DateTime.utc(2027, 1, 10));
    await _pump(tester, source: FakeRooms(old));
    expect(find.textContaining('may have changed'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await _pump(
      tester,
      source: FakeRooms(
        old,
        newer: schedule(
          rooms: [
            room('3.999', [lesson(540, 590)]),
          ],
        ),
      ),
    );
    expect(find.text('3.999'), findsOneWidget);
    expect(find.textContaining('may have changed'), findsNothing);
  });

  testWidgets('a screen left open asks again after an hour', (tester) async {
    var now = _noon;
    final source = FakeRooms(schedule());
    await _pump(tester, source: source, clock: () => now);
    source.newer = schedule(
      checkedAt: DateTime.utc(2027, 1, 20, 7, 30),
      rooms: [
        room('3.999', [lesson(540, 590)]),
      ],
    );
    now = _noon.add(const Duration(minutes: 59));
    await tester.pump(const Duration(seconds: 20));
    await tester.pumpAndSettle();
    expect(find.text('3.999'), findsNothing);

    now = _noon.add(const Duration(hours: 1));
    await tester.pump(const Duration(seconds: 20));
    await tester.pumpAndSettle();
    expect(find.text('3.999'), findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits large text in ${locale.languageCode}', (tester) async {
      await _pump(tester, locale: locale, textScale: 1.3);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(NumerIconAction).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('3.302'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the note stands centred at the bottom of the page', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await _pump(tester);
    final source = find.textContaining('From the timetable of');
    expect(tester.getCenter(source).dx, 180);
    expect(tester.getBottomLeft(source).dy, greaterThan(1000));

    final library = find.text('Library');
    await tester.ensureVisible(library);
    await tester.tap(library);
    await tester.pumpAndSettle();
    final note = find.textContaining('The library site shows');
    expect(tester.getCenter(note).dx, 180);
    expect(tester.getBottomLeft(note).dy, inInclusiveRange(1200, 1390));
  });
}
