import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';

const _appStoreUrl = 'https://apps.apple.com/kz/app/numer-app/id6759787785';
const _googlePlayUrl =
    'https://play.google.com/store/apps/details?id=app.anx.numer';
const _maxWidth = 520.0;

// shown instead of the app when this build is older than the supported minimum
class UpdateRequiredScreen extends StatefulWidget {
  const UpdateRequiredScreen({super.key, required this.onRecheck});

  // a wrong minimum must stop blocking soon after it is corrected
  final Future<void> Function() onRecheck;

  @override
  State<UpdateRequiredScreen> createState() => _UpdateRequiredScreenState();
}

class _UpdateRequiredScreenState extends State<UpdateRequiredScreen>
    with WidgetsBindingObserver {
  static const _recheckInterval = Duration(seconds: 60);

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        widget.onRecheck();
        _startTimer();
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _timer?.cancel();
      case AppLifecycleState.inactive:
        break;
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_recheckInterval, (_) => widget.onRecheck());
  }

  Future<void> _openStore() async {
    final isApple =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    await launchUrl(
      Uri.parse(isApple ? _appStoreUrl : _googlePlayUrl),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(NumerSpace.xl),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - NumerSpace.xl * 2,
                  maxWidth: _maxWidth,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox.shrink(),
                    Column(
                      children: [
                        AuthBrand(title: l10n.updateRequiredTitle),
                        const SizedBox(height: NumerSpace.sm),
                        Text(
                          l10n.updateRequiredBody,
                          textAlign: TextAlign.center,
                          style: context.text.meta,
                        ),
                        const SizedBox(height: NumerSpace.xl),
                      ],
                    ),
                    FilledButton(
                      onPressed: _openStore,
                      child: Text(l10n.updateRequiredAction),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
