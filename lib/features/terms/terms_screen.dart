import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:numer_app/core/config/about_links.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import 'terms_agreement.dart';
import 'terms_sheet.dart';

class TermsScreen extends StatefulWidget {
  const TermsScreen({
    super.key,
    required this.onAccept,
    required this.onSignOut,
    this.launch = launchUrl,
  });

  final Future<void> Function() onAccept;
  final VoidCallback onSignOut;
  final Future<bool> Function(Uri url, {LaunchMode mode}) launch;

  @override
  State<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen> {
  bool _saving = false;

  Future<void> _accept() async {
    if (_saving) return;
    final failure = AppLocalizations.of(context)!.termsAcceptFailed;
    setState(() => _saving = true);
    try {
      await widget.onAccept();
    } on HiveError {
      _showError(failure);
    } on FileSystemException {
      _showError(failure);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openPrivacy() => widget.launch(
    Uri.parse(privacyPolicyUrl),
    mode: LaunchMode.externalApplication,
  );

  void _showError(String message) {
    if (!mounted) return;
    showAppMessage(context, message, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(NumerSpace.xxl),
                  child: Column(
                    children: [
                      Text(
                        l10n.termsTitle,
                        style: context.text.screenTitle,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: NumerSpace.md),
                      TermsAgreement(
                        onTerms: () => showTermsSheet(context),
                        onPrivacy: _openPrivacy,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _actions(l10n),
          ],
        ),
      ),
    );
  }

  Widget _actions(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.all(NumerSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          onPressed: _saving ? null : _accept,
          child: NumerButtonChild(
            label: l10n.termsAccept,
            loading: _saving,
            loadingHint: l10n.loadingHint,
          ),
        ),
        TextButton(
          onPressed: _saving ? null : widget.onSignOut,
          child: Text(l10n.signOut),
        ),
      ],
    ),
  );
}
