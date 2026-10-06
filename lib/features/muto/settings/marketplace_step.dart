import 'dart:async';

import 'package:flutter/material.dart';
import 'package:muto_feature/muto_feature.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/config/app_config_service.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import '../community_rules_list.dart';
import 'marketplace_contacts.dart';
import 'marketplace_contacts_step.dart';

enum _Step { contacts, blocked, rules }

// steps of its own, so what is typed outlives a look at the other two
class MarketplaceStep extends StatefulWidget {
  const MarketplaceStep({super.key, required this.uid, required this.onSaved});

  final String uid;
  final VoidCallback onSaved;

  @override
  State<MarketplaceStep> createState() => _MarketplaceStepState();
}

class _MarketplaceStepState extends State<MarketplaceStep> {
  final _focus = NumerSheetFocusMode();
  late final ModuleSession _session = context.read<ModuleSession>();
  late final MarketplaceContacts _known = context.read<MarketplaceContacts>();
  MutoAccount? _account;
  ContactsDraft? _draft;
  MutoFailure? _failure;
  _Step _step = _Step.contacts;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final baseUrl = context.read<AppConfigService>().moduleBaseUrl('muto');
    if (baseUrl == null) return;
    _account = MutoAccount(
      baseUri: baseUrl,
      session: MutoHostSession(
        idToken: _session.idTokenFor(widget.uid),
        accountId: widget.uid,
        onSessionExpired: () => _session.renewFor(widget.uid),
      ),
    );
    unawaited(_load());
  }

  @override
  void dispose() {
    _account?.dispose();
    _draft?.dispose();
    _focus.dispose();
    super.dispose();
  }

  // another account may have signed in while the answer was on its way
  bool get _isOurs => mounted && _session.isCurrent(widget.uid);

  Future<void> _load() async {
    try {
      final contacts = await _account!.contacts();
      if (!_isOurs) return;
      setState(() => _draft = ContactsDraft(contacts));
      await _known.remember(widget.uid, contacts.shown);
    } on MutoFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    }
  }

  void _retry() {
    setState(() => _failure = null);
    unawaited(_load());
  }

  Future<void> _save() async {
    final draft = _draft!;
    _focus.release();
    setState(() {
      _isSaving = true;
      _failure = null;
    });
    try {
      final saved = await _account!.saveContacts(
        draft.value,
        from: draft.saved,
      );
      if (!_isOurs) return;
      await _known.remember(widget.uid, saved.shown);
      if (mounted) widget.onSaved();
    } on MutoFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _go(_Step step) => setState(() => _step = step);

  void _back() => _go(_Step.contacts);

  @override
  Widget build(BuildContext context) => NumerSheetStepsScope(
    onBack: _step == _Step.contacts ? null : _back,
    isBusy: _isSaving,
    child: NumerStepMorph(
      hasSize: false,
      child: KeyedSubtree(key: ValueKey(_step), child: _body(context)),
    ),
  );

  Widget _body(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return switch (_step) {
      _Step.contacts => MarketplaceContactsStep(
        draft: _draft,
        focus: _focus,
        failure: _failure,
        isSaving: _isSaving,
        onRetry: _retry,
        onSave: _save,
        onBlocked: () => _go(_Step.blocked),
        onRules: () => _go(_Step.rules),
      ),
      _Step.blocked => _inner(
        l10n.mutoBlockedSellers,
        BlockedSellerList(blocks: _account!.blocks),
      ),
      _Step.rules => _inner(
        l10n.communityRulesTitle,
        const CommunityRulesList(),
      ),
    };
  }

  Widget _inner(String title, Widget child) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NumerSheetBar(title: title, onBack: _back),
      const SizedBox(height: NumerSpace.md),
      child,
    ],
  );
}
