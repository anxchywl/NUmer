import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/features/home/home.dart';

import 'home_harness.dart';

HomeActions _actions(
  List<String> opened,
  String from, {
  bool hasGpa = true,
  Set<String> modules = const {'clavis'},
}) => HomeActions(
  openStudy: () => opened.add('study $from'),
  openHabits: () {},
  openGroups: () {},
  openGpa: hasGpa ? () => opened.add('gpa $from') : null,
  openableModules: modules,
  openUpcoming: (_, _) => true,
  openInModule: (_, _) => false,
);

void main() {
  testWidgets('only a new offer builds the faces again', (tester) async {
    phoneSize(tester);
    final opened = <String>[];
    final shown = ValueNotifier(_actions(opened, 'first'));
    addTearDown(shown.dispose);
    final home = HomeHarness();
    await home.pump(
      tester,
      wrap: (screen) => ValueListenableBuilder(
        valueListenable: shown,
        builder: (context, actions, _) => HomeScreen(
          actions: actions,
          faceBuilder: home.fakeFace,
          previewBuilder: home.fakePreview,
          studiedOn: (_) => false,
        ),
      ),
    );
    await waitHome(tester);
    final before = {...home.faceBuilds};

    // what the shell does with every change of tab
    shown.value = _actions(opened, 'second', modules: {'clavis'});
    await tester.pump();
    expect(home.faceBuilds, before);

    shown.value = _actions(opened, 'third', modules: {'clavis', 'events'});
    await tester.pump();
    expect(home.faceBuilds.values, everyElement(2));

    shown.value = _actions(opened, 'fourth', hasGpa: false);
    await tester.pump();
    expect(home.faceBuilds.values, everyElement(3));
  });

  test('kept actions call the current ones', () {
    final opened = <String>[];
    var now = _actions(opened, 'first');
    final kept = HomeActions.latest(() => now);
    now = _actions(opened, 'second');
    kept.openStudy();
    kept.openGpa!();
    expect(opened, ['study second', 'gpa second']);
  });
}
