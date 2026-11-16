import 'package:flutter/material.dart';
import 'package:muto_feature/muto_feature.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/identity/module_session.dart';

class MutoModuleBody extends StatefulWidget {
  const MutoModuleBody({super.key});

  @override
  State<MutoModuleBody> createState() => _MutoModuleBodyState();
}

class _MutoModuleBodyState extends State<MutoModuleBody> {
  MutoHostSession? _host;
  late final MutoDependencies _dependencies;
  late final MutoConfig _config;

  @override
  void initState() {
    super.initState();
    final session = context.read<ModuleSession>();
    final uid = session.currentUid;
    final baseUrl = context.read<AppConfigService>().moduleBaseUrl('muto');
    if (uid == null || baseUrl == null) return;
    _host = MutoHostSession(
      idToken: session.idTokenFor(uid),
      accountId: uid,
      onSessionExpired: () => session.renewFor(uid),
    );
    _dependencies = createRemoteDependencies(baseUri: baseUrl);
    _config = MutoConfig.remote(baseUri: baseUrl);
  }

  @override
  Widget build(BuildContext context) {
    final host = _host;
    if (host == null) return const SizedBox.shrink();
    return MutoFeature(
      session: host,
      dependencies: _dependencies,
      config: _config,
      chrome: MutoChrome.host,
    );
  }
}
