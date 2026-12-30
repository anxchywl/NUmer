import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:numer_app/core/config/about_links.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'terms_sheet.dart';

const _linkMark = '\u0001';
const _rowHeight = 48.0;

// both documents, each ticked on its own
class TermsChecks extends StatelessWidget {
  const TermsChecks({
    super.key,
    required this.hasTerms,
    required this.hasPrivacy,
    required this.onTerms,
    required this.onPrivacy,
    this.launch = launchUrl,
  });

  final bool hasTerms;
  final bool hasPrivacy;
  final ValueChanged<bool> onTerms;
  final ValueChanged<bool> onPrivacy;
  final Future<bool> Function(Uri url, {LaunchMode mode}) launch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CheckRow(
          isOn: hasTerms,
          onChanged: onTerms,
          sentence: l10n.termsCheck(_linkMark),
          link: l10n.termsCheckLink,
          onLink: () => showTermsSheet(context),
        ),
        _CheckRow(
          isOn: hasPrivacy,
          onChanged: onPrivacy,
          sentence: l10n.privacyCheck(_linkMark),
          link: l10n.privacyCheckLink,
          onLink: () => launch(
            Uri.parse(privacyPolicyUrl),
            mode: LaunchMode.externalApplication,
          ),
        ),
      ],
    );
  }
}

class _CheckRow extends StatefulWidget {
  const _CheckRow({
    required this.isOn,
    required this.onChanged,
    required this.sentence,
    required this.link,
    required this.onLink,
  });

  final bool isOn;
  final ValueChanged<bool> onChanged;
  final String sentence;
  final String link;
  final VoidCallback onLink;

  @override
  State<_CheckRow> createState() => _CheckRowState();
}

class _CheckRowState extends State<_CheckRow> {
  late final _link = TapGestureRecognizer()..onTap = () => widget.onLink();

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  void _toggle() {
    NumerFeedback.play(widget.isOn ? NumerTouch.off : NumerTouch.on);
    widget.onChanged(!widget.isOn);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: _toggle,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _rowHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
        child: Row(
          spacing: NumerSpace.md,
          children: [
            _tick(context),
            Expanded(child: _words(context)),
          ],
        ),
      ),
    ),
  );

  Widget _tick(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      enabled: true,
      checked: widget.isOn,
      label: widget.sentence.replaceFirst(_linkMark, widget.link),
      onTap: _toggle,
      child: AnimatedSwitcher(
        duration: NumerMotion.of(context, NumerMotion.fast),
        child: Icon(
          widget.isOn ? Icons.check_circle : Icons.circle_outlined,
          key: ValueKey(widget.isOn),
          color: widget.isOn ? scheme.primary : scheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _words(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final parts = widget.sentence.split(_linkMark);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: parts.first),
          TextSpan(
            text: widget.link,
            recognizer: _link,
            style: context.text.body.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.underline,
              decorationColor: scheme.primary,
            ),
          ),
          TextSpan(text: parts.last),
        ],
      ),
      style: context.text.body.copyWith(color: scheme.onSurfaceVariant),
    );
  }
}
