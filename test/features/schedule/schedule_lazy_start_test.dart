import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/modules/open_module.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/campus/campus.dart';
import 'package:numer_app/features/schedule/schedule.dart';
import 'package:numer_app/features/schedule/schedule_screen.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/module_fakes.dart';
import 'schedule_fixture.dart';

void main() {
  testWidgets('the timetable is read only when the module opens', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final source = FakeTimetable(timetable());
    // the registered descriptor, with the sample in place of the real source
    final sampled = ModuleDescriptor(
      id: scheduleModule.id,
      title: scheduleModule.title,
      subtitle: scheduleModule.subtitle,
      icon: scheduleModule.icon,
      section: scheduleModule.section,
      flagId: scheduleModule.flagId,
      preview: scheduleModule.preview,
      builder: (_) => NumerModuleScaffold.bare(
        title: 'Schedule',
        body: ScheduleScreen(source: source, openPlans: FakePlans.new),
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

    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(source.reads, 1);
    expect(find.byType(ScheduleScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(ScheduleScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
