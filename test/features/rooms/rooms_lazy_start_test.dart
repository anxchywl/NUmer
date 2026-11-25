import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/modules/open_module.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/campus/campus.dart';
import 'package:numer_app/features/rooms/rooms.dart';
import 'package:numer_app/features/rooms/rooms_screen.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/module_fakes.dart';
import 'rooms_fixture.dart';

void main() {
  testWidgets('the timetable is read only when the module opens', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final source = FakeRooms(schedule());
    // the registered descriptor, with the sample in place of the real source
    final sampled = ModuleDescriptor(
      id: roomsModule.id,
      title: roomsModule.title,
      subtitle: roomsModule.subtitle,
      icon: roomsModule.icon,
      section: roomsModule.section,
      flagId: roomsModule.flagId,
      preview: roomsModule.preview,
      builder: (_) => NumerModuleScaffold.bare(
        title: 'Classrooms',
        body: RoomsScreen(source: source),
      ),
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppState>(create: (_) => FakeAppState()),
          ChangeNotifierProvider<AuthController>(
            create: (_) => FakeAuthController(),
          ),
        ],
        child: MaterialApp(
          theme: NumerTheme.build(
            seed: Colors.indigo,
            brightness: Brightness.light,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => CampusScreen(
              modules: [sampled],
              onOpen: (module) => openModule(context, module),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(source.reads, 0);

    await tester.tap(find.text('Classrooms'));
    await tester.pumpAndSettle();
    expect(source.reads, 1);
    expect(find.byType(RoomsScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(RoomsScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
