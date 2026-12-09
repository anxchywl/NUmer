import 'dart:async';

import 'package:flutter/material.dart';
import 'package:muto_feature/muto_feature.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/identity/module_session.dart';

import 'community_rules_gate.dart';
import 'settings/marketplace_contacts.dart';

class MutoModuleBody extends StatefulWidget {
  const MutoModuleBody({super.key, this.initialListingId});

  final String? initialListingId;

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
      initialListingId: widget.initialListingId,
      onContacts: (shown) {
        final isCurrent = context.read<ModuleSession>().isCurrent(
          host.accountId,
        );
        if (!isCurrent) return;
        final contacts = context.read<MarketplaceContacts>();
        unawaited(contacts.remember(host.accountId, shown));
      },
      beforeFirstListing: () async {
        final session = context.read<ModuleSession>();
        final prefs = await SharedPreferences.getInstance();
        if (!context.mounted || !session.isCurrent(host.accountId)) {
          return false;
        }
        return confirmCommunityRules(context, prefs, host.accountId);
      },
    );
  }
}
