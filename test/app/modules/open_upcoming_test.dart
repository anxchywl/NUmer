import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/modules/open_upcoming.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/upcoming/upcoming_item.dart';
import 'package:numer_ui/numer_ui.dart';

final _module = ModuleDescriptor(
  id: 'clavis',
  title: (_) => 'Piano room',
  subtitle: (_) => '',
  icon: Icons.piano_outlined,
  section: ModuleSection.campus,
  flagId: 'clavis',
  builder: (_) => const NumerModuleScaffold(title: 'x', body: SizedBox()),
);

final _item = UpcomingItem(
  id: 'clavis:b1',
  moduleId: 'clavis',
  kind: UpcomingKind.pianoBooking,
  title: 'Piano room',
  startsAt: DateTime.utc(2100),
  route: '/module/clavis',
);

class _Recorder extends NavigatorObserver {
  final List<String?> pushed = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute != null) pushed.add(route.settings.name);
  }
}

Future<(bool, List<String?>)> _open(
  WidgetTester tester,
  List<ModuleDescriptor> visible,
) async {
  final recorder = _Recorder();
  late bool opened;
  await tester.pumpWidget(
    MaterialApp(
      navigatorObservers: [recorder],
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => opened = openUpcomingItem(context, _item, visible),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return (opened, recorder.pushed);
}

void main() {
  testWidgets('an item of a visible module opens it', (tester) async {
    final (opened, pushed) = await _open(tester, [_module]);

    expect(opened, isTrue);
    expect(pushed, ['/module/clavis']);
  });

  testWidgets('an item of a hidden module opens nothing', (tester) async {
    final (opened, pushed) = await _open(tester, const []);

    expect(opened, isFalse);
    expect(pushed, isEmpty);
  });

  testWidgets('an item that knows its event opens that event', (tester) async {
    for (final token in ['token-1', null]) {
      String? opened = 'nothing';
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            openUpcomingItem(
              context,
              UpcomingItem(
                id: 'clavis:b1',
                moduleId: 'clavis',
                kind: UpcomingKind.eventReminder,
                title: 'Concert',
                startsAt: DateTime.utc(2100),
                route: '/module/clavis',
                moduleItem: token,
              ),
              [_module],
              open: (_, _, {item}) => opened = item,
            );
            return const SizedBox();
          },
        ),
      );
      expect(opened, token);
    }
  });
}
