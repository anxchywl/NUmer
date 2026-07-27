import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:numer_app/l10n/app_localizations.dart';

Future<void> _pump(
  WidgetTester tester,
  PageController tabs, {
  bool isStill = false,
}) => tester.pumpWidget(
  MaterialApp(
    theme: NumerTheme.build(seed: Colors.indigo, brightness: Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: PageView(
      controller: tabs,
      children: [
        for (var tab = 0; tab < 5; tab++)
          _Alive(
            child: tab == 3
                ? Center(
                    child: NudgeButton(
                      name: 'Aru',
                      nudged: false,
                      isStill: isStill,
                      onTap: () {},
                    ),
                  )
                : const SizedBox.expand(),
          ),
      ],
    ),
  ),
);

class _Alive extends StatefulWidget {
  const _Alive({required this.child});

  final Widget child;

  @override
  State<_Alive> createState() => _AliveState();
}

class _AliveState extends State<_Alive> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

// whether the finger moves within one round of pokes
Future<bool> _pokes(WidgetTester tester) async {
  var moved = false;
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    moved = moved || tester.hasRunningAnimations;
  }
  return moved;
}

void main() {
  testWidgets('a finger on the groups tab pokes only while it is shown', (
    tester,
  ) async {
    final tabs = PageController(initialPage: 3);
    addTearDown(tabs.dispose);
    await _pump(tester, tabs);
    expect(await _pokes(tester), isTrue);

    tabs.jumpToPage(4);
    await tester.pump(const Duration(seconds: 1));
    expect(await _pokes(tester), isFalse);

    tabs.jumpToPage(3);
    await tester.pump();
    expect(await _pokes(tester), isTrue);
  });

  testWidgets('the finger goes on after the device turns', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    final tabs = PageController(initialPage: 3);
    addTearDown(tabs.dispose);
    await _pump(tester, tabs);

    tester.view.physicalSize = const Size(844, 390);
    // the poke that was planned before the turn still comes
    await _pokes(tester);
    expect(await _pokes(tester), isTrue);
  });

  testWidgets('a member who studied is not poked at', (tester) async {
    final tabs = PageController(initialPage: 3);
    addTearDown(tabs.dispose);
    await _pump(tester, tabs, isStill: true);
    expect(await _pokes(tester), isFalse);
  });
}
