import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/widgets/settings/settings_hold_button.dart';
import 'package:numer_app/features/account/widgets/settings/settings_delete_phrase_sheet.dart';
import 'package:numer_app/features/account/widgets/settings/settings_delete_warning.dart';

import '../../shared/sheet_focus_harness.dart';
import 'settings_fakes.dart';

Future<List<bool>> _open(WidgetTester tester) async {
  final results = <bool>[];
  await openSheet(
    tester,
    (context) async => results.add(await showDeleteWarningSheet(context)),
  );
  return results;
}

Future<void> _hold(WidgetTester tester, Duration duration) async {
  final hold = await tester.startGesture(
    tester.getCenter(find.byType(HoldToConfirmButton)),
  );
  // the press registers after the gesture arena settles
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(duration);
  await tester.pump(const Duration(milliseconds: 100));
  await hold.up();
  await tester.pumpAndSettle();
}

void main() {
  const copy = {
    'en': [
      'This action is permanent and cannot be undone.',
      'Your group membership and any group you created',
      'Marketplace listings, Piano room bookings and Events requests',
    ],
    'ru': [
      'Это действие необратимо, отменить его нельзя.',
      'Участие в группе и созданные вами группы',
      'Объявления в Маркетплейсе, брони комнаты с пианино и заявки в Событиях',
    ],
    'kk': [
      'Бұл әрекет біржола орындалады, оны кері қайтару мүмкін емес.',
      'Топтағы мүшелігіңіз және өзіңіз құрған топтар',
      'Маркетплейстегі хабарландырулар, фортепиано бөлмесінің брондары '
          'және Іс-шаралардағы өтінімдер',
    ],
  };
  for (final entry in copy.entries) {
    testWidgets('the warning names what goes in ${entry.key}', (tester) async {
      await pumpSettings(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDeleteWarningSheet(context),
              child: const Text('open'),
            ),
          ),
        ),
        language: entry.key,
        textScale: 1.3,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      for (final line in entry.value) {
        expect(find.text(line), findsOneWidget);
      }
      expect(find.textContaining('•'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('cancel closes the warning without confirming', (tester) async {
    final results = await _open(tester);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(results, [false]);
  });

  testWidgets('letting go before five seconds does nothing', (tester) async {
    await _open(tester);

    await _hold(tester, const Duration(milliseconds: 4500));

    expect(find.text('Final confirmation'), findsNothing);
  });

  testWidgets('the hold button is a full touch target', (tester) async {
    await _open(tester);

    expect(tester.getSize(find.byType(HoldToConfirmButton)).height, 48);
  });

  testWidgets('cancelling the phrase rearms the hold', (tester) async {
    final results = await _open(tester);
    await _hold(tester, const Duration(seconds: 5));

    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();
    expect(find.text('Final confirmation'), findsNothing);
    expect(results, isEmpty);

    await _hold(tester, const Duration(seconds: 5));

    expect(find.text('Final confirmation'), findsOneWidget);
  });

  const phrases = {
    'en': [
      'Final confirmation',
      'I really want to delete my account',
      'Delete forever',
    ],
    'ru': [
      'Последнее подтверждение',
      'Я действительно хочу удалить аккаунт',
      'Удалить навсегда',
    ],
    'kk': [
      'Соңғы растау',
      'Есептік жазбамды шынымен жойғым келеді',
      'Біржола жою',
    ],
  };
  for (final entry in phrases.entries) {
    final [title, phrase, button] = entry.value;
    testWidgets('only the ${entry.key} phrase deletes', (tester) async {
      final results = <bool>[];
      await pumpSettings(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  results.add(await showDeletePhraseSheet(context)),
              child: const Text('open'),
            ),
          ),
        ),
        language: entry.key,
        textScale: 1.3,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      final confirm = find.widgetWithText(FilledButton, button);

      await tester.enterText(find.byType(TextField), 'delete');
      await tester.pump();
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

      await tester.enterText(find.byType(TextField), phrase);
      await tester.pump();
      await tester.tap(confirm);
      await tester.pumpAndSettle();

      expect(results, [true]);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('hold and phrase together confirm the deletion', (tester) async {
    final results = await _open(tester);
    await _hold(tester, const Duration(seconds: 5));

    await tester.enterText(
      find.byType(TextField),
      'I really want to delete my account',
    );
    await tester.pump();
    await tester.tap(find.text('Delete forever'));
    await tester.pumpAndSettle();

    expect(results, [true]);
    expect(find.byType(HoldToConfirmButton), findsNothing);
  });
}
