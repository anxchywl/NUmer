import 'dart:async';

// the events package does not export ApiException publicly yet
import 'package:events_feature/core/exceptions.dart' show ApiException;
import 'package:events_feature/events_host.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:numer_app/core/identity/id_token_provider.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/l10n/app_localizations.dart';

Future<bool> _openExternal(Uri url) =>
    launchUrl(url, mode: LaunchMode.externalApplication);

class EventsTelegramMenu extends StatefulWidget {
  const EventsTelegramMenu({
    super.key,
    this.requestLink = requestEventsTelegramLink,
    this.isLinked = eventsTelegramLinked,
    this.open = _openExternal,
  });

  final Future<Uri> Function() requestLink;
  final Future<bool> Function() isLinked;
  final Future<bool> Function(Uri) open;

  @override
  State<EventsTelegramMenu> createState() => _EventsTelegramMenuState();
}

class _EventsTelegramMenuState extends State<EventsTelegramMenu>
    with WidgetsBindingObserver {
  final _menu = MenuController();
  late final ModuleSession _session;
  late final String? _uid;
  bool _showAction = true;
  bool _checking = false;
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

  Future<void> _toggleMenu() async {
    if (!_isActive || _checking || _linking) return;
    if (_menu.isOpen) {
      _menu.close();
      return;
    }
    setState(() => _checking = true);
    final linked = await _status();
    if (!_isActive) return;
    _updateMenu(linked);
    if (linked == false) _menu.open();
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

  void _updateMenu(bool? linked) {
    if (linked != false && _menu.isOpen) _menu.close();
    setState(() {
      _showAction = linked == false;
      _checking = false;
    });
  }

  Future<void> _link() async {
    if (!_isActive || _linking) return;
    setState(() => _linking = true);
    try {
      final url = await widget.requestLink();
      if (!_isActive) return;
      final launch = _launch(url);
      _pendingLaunch = launch;
      if (!await launch && _isActive) {
        if (identical(_pendingLaunch, launch)) _pendingLaunch = null;
        _showFailure();
      }
    } on ConflictException {
      if (_isActive) _showResult(true);
    } on StateError {
      if (_isActive) _updateMenu(null);
    } on ApiException {
      if (_isActive) _showFailure();
    } on FirebaseAuthException {
      if (_isActive) _showFailure();
    } on SignedOutException {
      if (_isActive) _updateMenu(null);
    } finally {
      if (mounted) setState(() => _linking = false);
    }
  }

  Future<bool> _launch(Uri url) async {
    try {
      return await widget.open(url);
    } on PlatformException {
      return false;
    }
  }

  Future<void> _checkAfterLaunch(Future<bool> launch) async {
    if (!await launch || !_isActive) return;
    final linked = await _status();
    if (!_isActive) return;
    if (linked == null) {
      _updateMenu(null);
      _showFailure();
      return;
    }
    _showResult(linked);
  }

  void _showResult(bool linked) {
    _updateMenu(linked);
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
    if (!_showAction) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return MenuAnchor(
      controller: _menu,
      menuChildren: [
        MenuItemButton(
          onPressed: _linking ? null : _link,
          child: Text(l10n.eventsLinkTelegram),
        ),
      ],
      builder: (context, _, _) => IconButton(
        icon: const Icon(Icons.more_vert),
        tooltip: l10n.moduleMenu,
        onPressed: _checking || _linking ? null : _toggleMenu,
      ),
    );
  }
}
