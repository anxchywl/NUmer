import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/account/widgets/settings/settings_delete_confirm.dart';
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

    final hold = await tester.startGesture(
      tester.getCenter(find.byType(HoldToConfirmButton)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 4500));
    await hold.up();
    await tester.pumpAndSettle();

    expect(find.byType(DeleteAccountTextConfirmDialog), findsNothing);
  });

  testWidgets('holding five seconds asks for the phrase', (tester) async {
    final results = await _open(tester);

    final hold = await tester.startGesture(
      tester.getCenter(find.byType(HoldToConfirmButton)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 100));
    await hold.up();
    await tester.pumpAndSettle();
    expect(find.byType(DeleteAccountTextConfirmDialog), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'I really want to delete my account',
    );
    await tester.pump();
    await tester.tap(find.text('Delete Forever'));
    await tester.pumpAndSettle();

    expect(results, [true]);
  });
}
