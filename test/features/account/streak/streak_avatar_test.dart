import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/account/account.dart';
import 'package:numer_app/features/account/widgets/streak/streak_figure.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

class _State extends ChangeNotifier implements AppState {
  @override
  int get streakCount => 7;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('the stars go on from page to page', (tester) async {
    final state = _State();
    addTearDown(state.dispose);
    Future<void> show(int page) => tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          theme: NumerTheme.build(
            seed: Colors.indigo,
            brightness: Brightness.light,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Stack(
            children: [
              for (var i = 0; i < 2; i++)
                Offstage(
                  key: ValueKey(i),
                  offstage: i != page,
                  child: TickerMode(
                    enabled: i == page,
                    child: const StreakAvatar(size: 32, child: SizedBox()),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    double at(int page) => tester
        .widgetList<StreakFigure>(
          find.byType(StreakFigure, skipOffstage: false),
        )
        .elementAt(page)
        .seconds
        .value;
    Future<void> wait(int frames) async {
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await show(0);
    await wait(40);
    final left = at(0);
    expect(left, greaterThan(1.5));

    await show(1);
    expect(at(1), closeTo(left, 0.06));
    await wait(20);
    final further = at(1);
    expect(further, closeTo(left + 1, 0.15));

    await show(0);
    expect(at(0), closeTo(further, 0.06));
    await wait(10);
    expect(at(0), closeTo(further + 0.5, 0.15));
    await tester.pumpWidget(const SizedBox());
  });
}
