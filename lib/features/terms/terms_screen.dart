import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:numer_app/core/config/about_links.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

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

  Future<void> _open(String url) async {
    final opened = await widget.launch(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (opened || !mounted) return;
    _showError(AppLocalizations.of(context)!.linkOpenFailed);
  }

  void _showError(String message) {
    if (!mounted) return;
    showAppMessage(context, message, isError: true);
  }

  List<Widget> _keyPoints(AppLocalizations l10n) => [
    for (final point in [
      l10n.termsRuleContent,
      l10n.termsRuleMarketplace,
      l10n.termsRuleGroups(supportEmail),
      l10n.termsRuleEnforcement,
    ]) ...[
      Text(point, style: context.text.body),
      const SizedBox(height: NumerSpace.md),
    ],
  ];

  Widget _actions(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(NumerSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.termsAgreement,
            style: context.text.meta,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: NumerSpace.md),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  NumerSpace.lg,
                  NumerSpace.xxl,
                  NumerSpace.lg,
                  NumerSpace.lg,
                ),
                children: [
                  Text(l10n.termsTitle, style: context.text.screenTitle),
                  const SizedBox(height: NumerSpace.sm),
                  Text(l10n.termsIntro, style: context.text.sectionTitle),
                  const SizedBox(height: NumerSpace.xl),
                  ..._keyPoints(l10n),
                  NumerRow(
                    title: l10n.termsReadFull,
                    showChevron: true,
                    onTap: () => _open(termsOfUseUrl),
                  ),
                  NumerRow(
                    title: l10n.privacyPolicy,
                    showChevron: true,
                    onTap: () => _open(privacyPolicyUrl),
                  ),
                ],
              ),
            ),
            _actions(l10n),
          ],
        ),
      ),
    );
  }
}
