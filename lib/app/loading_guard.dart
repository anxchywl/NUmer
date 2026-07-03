import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/app/launch/launch_controller.dart';
import 'package:numer_app/app/launch/launch_scope.dart';
import 'package:numer_app/l10n/app_localizations.dart';

// well past a first sign-in's 15 s wait, which already holds its reconnect retries
const loadingStallLimit = Duration(seconds: 45);

// a normal launch is done by then, so only a slow one pays for the session check
const loadingSlowAfter = Duration(seconds: 3);

// a signed-in wait that ends in an error with retry and sign out instead of spinning forever
class LoadingGuard extends StatefulWidget {
  const LoadingGuard({
    super.key,
    required this.loader,
    required this.onRetry,
    required this.onSignOut,
    this.failed = false,
    this.onSlow,
    this.limit = loadingStallLimit,
    this.slowAfter = loadingSlowAfter,
  });

  final Widget loader;
  final bool failed;
  final Future<void> Function() onRetry;
  final VoidCallback onSignOut;
  final VoidCallback? onSlow;
  final Duration limit;
  final Duration slowAfter;

  @override
  State<LoadingGuard> createState() => _LoadingGuardState();
}

class _LoadingGuardState extends State<LoadingGuard> {
  Timer? _slowTimer;
  Timer? _limitTimer;
  bool _stalled = false;
  bool _retrying = false;

  @override
  void initState() {
    super.initState();
    _startTimers();
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    _limitTimer?.cancel();
    super.dispose();
  }

  void _startTimers() {
    _slowTimer?.cancel();
    _limitTimer?.cancel();
    final onSlow = widget.onSlow;
    if (onSlow != null) _slowTimer = Timer(widget.slowAfter, onSlow);
    _limitTimer = Timer(widget.limit, () {
      if (mounted) setState(() => _stalled = true);
    });
  }

  Future<void> _retry() async {
    setState(() {
      _stalled = false;
      _retrying = true;
    });
    _startTimers();
    try {
      await widget.onRetry();
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_retrying || !(_stalled || widget.failed)) return widget.loader;
    return LaunchMarker(
      view: LaunchView.screen,
      child: LoadFailedView(
        message: AppLocalizations.of(context)!.loadingProfileFailed,
        onRetry: () => unawaited(_retry()),
        onSignOut: widget.onSignOut,
      ),
    );
  }
}

class LoadFailedView extends StatelessWidget {
  const LoadFailedView({
    super.key,
    required this.message,
    required this.onRetry,
    required this.onSignOut,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NumerEmptyState(
                message: message,
                actionLabel: l10n.retry,
                onAction: onRetry,
                primaryAction: true,
              ),
              const SizedBox(height: NumerSpace.sm),
              TextButton(onPressed: onSignOut, child: Text(l10n.signOut)),
            ],
          ),
        ),
      ),
    );
  }
}
