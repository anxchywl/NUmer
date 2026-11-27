import 'package:flutter/material.dart';
import 'package:gradus_feature/gradus_feature.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'hive_transcript_repository.dart';

const ModuleDescriptor gradusModule = ModuleDescriptor(
  id: 'gradus',
  title: gradusTitle,
  subtitle: gradusSubtitle,
  icon: Icons.school_outlined,
  section: ModuleSection.study,
  flagId: 'gradus',
  builder: buildGradusModule,
);

String gradusTitle(AppLocalizations l10n) => l10n.moduleGradusTitle;

String gradusSubtitle(AppLocalizations l10n) => l10n.moduleGradusSubtitle;

NumerModuleScaffold buildGradusModule(BuildContext context) =>
    NumerModuleScaffold(
      title: AppLocalizations.of(context)!.moduleGradusTitle,
      body: const GradusModuleBody(),
    );

class GradusModuleBody extends StatefulWidget {
  const GradusModuleBody({super.key});

  @override
  State<GradusModuleBody> createState() => _GradusModuleBodyState();
}

class _GradusModuleBodyState extends State<GradusModuleBody> {
  GradusSession? _session;
  late final GradusDependencies _dependencies;
  late final GradusConfig _config;

  // built once, so a rebuild cannot swap what the controller was made from
  @override
  void initState() {
    super.initState();
    final uid = context.read<AuthController>().currentUser?.uid;
    if (uid == null) return;
    final session = context.read<ModuleSession>();
    final idToken = session.idTokenFor(uid);
    Future<bool> onSessionExpired() => session.renewFor(uid);
    final baseUrl = context.read<AppConfigService>().moduleBaseUrl('gradus');
    _session = GradusSession(
      idToken: idToken,
      accountId: uid,
      onSessionExpired: onSessionExpired,
    );
    _dependencies = GradusDependencies(
      transcript: HiveTranscriptRepository(appState: context.read<AppState>()),
      scales: const StaticGradeScaleRepository(),
      syllabus: baseUrl == null
          ? null
          : createSyllabusImporter(
              baseUri: baseUrl,
              idToken: idToken,
              onSessionExpired: onSessionExpired,
            ),
    );
    _config = baseUrl == null
        ? const GradusConfig.sample()
        : GradusConfig.remote(baseUri: baseUrl);
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    if (session == null) return const SizedBox.shrink();
    return GradusFeature(
      session: session,
      dependencies: _dependencies,
      config: _config,
      chrome: GradusChrome.host,
    );
  }
}
