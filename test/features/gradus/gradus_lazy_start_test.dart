import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/app/modules/module_registry.dart';
import 'package:numer_app/app/modules/open_module.dart';
import 'package:numer_app/core/config/app_config.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/features/gradus/gradus_module.dart';
import 'package:numer_app/features/study/study.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'gradus_fakes.dart';

Future<AppConfigService> _config() async {
  const flag = ModuleFlag(
    enabled: true,
    rollout: 0,
    allow: ['u1'],
    minBuild: 0,
  );
  SharedPreferences.setMockInitialValues({
    'app_config_v1': const AppConfig(
      minSupportedBuild: 0,
      modules: {'gradus': flag},
    ).toJson(),
  });
  return AppConfigService(
    prefs: await SharedPreferences.getInstance(),
    fetch: () async => null,
    build: 1,
  );
}

void main() {
  useGradusStorage();

  testWidgets('gradus starts only when its row is opened', (tester) async {
    var tokenCalls = 0;
    final config = await _config();
    final session = ModuleSession(
      idToken: ({bool forceRefresh = false}) async {
        tokenCalls++;
        return 'token';
      },
      currentUid: () => 'u1',
      signOut: () async {},
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppState>(create: (_) => FakeGradusState()),
          ChangeNotifierProvider<AuthController>(
            create: (_) => FakeAuthController(),
          ),
          ChangeNotifierProvider<AppConfigService>.value(value: config),
          Provider<ModuleSession>.value(value: session),
        ],
        child: MaterialApp(
          theme: NumerTheme.build(
            seed: Colors.indigo,
            brightness: Brightness.light,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => StudyScreen(
              modules: visibleModules(ModuleSection.study, config, 'u1'),
              onOpenModule: (d) => openModule(context, d),
            ),
          ),
        ),
      ),
    );

    expect(tokenCalls, 0);
    expect(find.byType(GradusModuleBody), findsNothing);

    await tester.ensureVisible(find.text('GPA'));
    await tester.tap(find.text('GPA'));
    await tester.pumpAndSettle();

    expect(find.byType(GradusModuleBody), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(GradusModuleBody), findsNothing);
    expect(tokenCalls, 0);
  });
}
