import 'dart:async';

// the events package does not export ApiException publicly yet
import 'package:events_feature/core/exceptions.dart' show ApiException;
import 'package:events_feature/events_host.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/identity/id_token_provider.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/links/open_outside.dart';
import 'package:numer_app/l10n/app_localizations.dart';

class EventsTelegramLink extends StatefulWidget {
  const EventsTelegramLink({
    super.key,
    this.requestLink = requestEventsTelegramLink,
    this.isLinked = eventsTelegramLinked,
    this.open = openOutside,
  });

  final Future<Uri> Function() requestLink;
  final Future<bool> Function() isLinked;
  final Future<bool> Function(Uri) open;

  @override
  State<EventsTelegramLink> createState() => _EventsTelegramLinkState();
}

class _EventsTelegramLinkState extends State<EventsTelegramLink>
    with WidgetsBindingObserver {
  late final ModuleSession _session;
  late final String? _uid;
  bool _isOffered = false;
  bool _linking = false;
  Future<bool>? _pendingLaunch;
  Future<bool?>? _pendingStatus;

  bool get _isActive => mounted && _uid != null && _session.isCurrent(_uid);

  @override
  void initState() {
    super.initState();
    _session = context.read<ModuleSession>();
    _uid = _session.currentUid;
    WidgetsBinding.instance.addObserver(this);
    unawaited(_offer());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final launch = _pendingLaunch;
    if (state != AppLifecycleState.resumed || launch == null) return;
    _pendingLaunch = null;
    unawaited(_checkAfterLaunch(launch));
  }

  Future<void> _offer() async {
    final linked = await _status();
    if (_isActive) _update(linked);
  }

  Future<bool?> _status() => _pendingStatus ??= _readStatus().whenComplete(
    () => _pendingStatus = null,
  );

  Future<bool?> _readStatus() async {
    if (!_isActive) return null;
    try {
      return await widget.isLinked();
    } on StateError {
      return null;
    } on ApiException {
      return null;
    } on FirebaseAuthException {
      return null;
    } on SignedOutException {
      return null;
    }
  }

  void _update(bool? linked) => setState(() => _isOffered = linked == false);

  Future<void> _link() async {
    if (!_isActive || _linking) return;
    setState(() => _linking = true);
    try {
      final url = await widget.requestLink();
      if (!_isActive) return;
      final launch = widget.open(url);
      _pendingLaunch = launch;
      if (!await launch && _isActive) {
        if (identical(_pendingLaunch, launch)) _pendingLaunch = null;
        _showFailure();
      }
    } on ConflictException {
      if (_isActive) _showResult(true);
    } on StateError {
      if (_isActive) _update(null);
    } on ApiException {
      if (_isActive) _showFailure();
    } on FirebaseAuthException {
      if (_isActive) _showFailure();
    } on SignedOutException {
      if (_isActive) _update(null);
    } finally {
      if (mounted) setState(() => _linking = false);
    }
  }

  Future<void> _checkAfterLaunch(Future<bool> launch) async {
    if (!await launch || !_isActive) return;
    final linked = await _status();
    if (!_isActive) return;
    if (linked == null) {
      _update(null);
      _showFailure();
      return;
    }
    _showResult(linked);
  }

  void _showResult(bool linked) {
    _update(linked);
    final l10n = AppLocalizations.of(context)!;
    showNumerMessage(
      context,
      linked ? l10n.eventsTelegramLinked : l10n.eventsTelegramNotLinked,
    );
  }

  void _showFailure() => showNumerMessage(
    context,
    AppLocalizations.of(context)!.eventsTelegramFailed,
    isError: true,
  );

  @override
  Widget build(BuildContext context) {
    if (!_isOffered) return const SizedBox.shrink();
    return IconButton(
      icon: const Icon(Icons.telegram),
      tooltip: AppLocalizations.of(context)!.eventsLinkTelegram,
      onPressed: _linking ? null : _link,
    );
  }
}
