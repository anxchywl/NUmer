import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const _termsMark = '\u0001';
const _privacyMark = '\u0002';
final _marks = RegExp('[$_termsMark$_privacyMark]');

// one sentence, the two documents in it are links
class TermsAgreement extends StatefulWidget {
  const TermsAgreement({
    super.key,
    required this.onTerms,
    required this.onPrivacy,
  });

  final VoidCallback onTerms;
  final VoidCallback onPrivacy;

  @override
  State<TermsAgreement> createState() => _TermsAgreementState();
}

class _TermsAgreementState extends State<TermsAgreement> {
  late final _terms = TapGestureRecognizer()..onTap = () => widget.onTerms();
  late final _privacy = TapGestureRecognizer()
    ..onTap = () => widget.onPrivacy();

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final words = context.text.body;
    final link = words.copyWith(
      color: scheme.primary,
      fontWeight: FontWeight.w500,
      decoration: TextDecoration.underline,
      decorationColor: scheme.primary,
    );
    final spans = <InlineSpan>[];
    // each language puts the links where its sentence needs them
    l10n
        .termsAgreement(_termsMark, _privacyMark)
        .splitMapJoin(
          _marks,
          onMatch: (match) {
            final isTerms = match[0] == _termsMark;
            spans.add(
              TextSpan(
                text: isTerms
                    ? l10n.termsAgreementTerms
                    : l10n.termsAgreementPrivacy,
                style: link,
                recognizer: isTerms ? _terms : _privacy,
              ),
            );
            return '';
          },
          onNonMatch: (text) {
            spans.add(TextSpan(text: text));
            return '';
          },
        );
    return Text.rich(
      TextSpan(children: spans),
      textAlign: TextAlign.center,
      style: words.copyWith(color: scheme.onSurfaceVariant),
    );
  }
}
