import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'terms_acceptance.dart';
import 'terms_screen.dart';

// keeps the app behind the terms screen until the account has accepted them,
// a new account ticks them in its profile setup instead
class TermsGate extends StatefulWidget {
  const TermsGate({
    super.key,
    required this.uid,
    required this.profile,
    this.isSettingUp = false,
    required this.onAccepted,
    required this.onSignOut,
    required this.child,
  });

  final String uid;
  final Map<String, dynamic>? profile;
  final bool isSettingUp;
  final VoidCallback onAccepted;
  final VoidCallback onSignOut;
  final Widget child;

  @override
  State<TermsGate> createState() => _TermsGateState();
}

class _TermsGateState extends State<TermsGate> {
  Future<void> _accept() async {
    await acceptCurrentTerms(widget.uid);
    widget.onAccepted();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final accepted =
        widget.isSettingUp || hasAcceptedTerms(widget.uid, widget.profile);
    return AnimatedSwitcher(
      duration: NumerMotion.of(context, NumerMotion.base),
      switchInCurve: NumerMotion.enter,
      switchOutCurve: NumerMotion.exit,
      child: accepted
          ? widget.child
          : TermsScreen(onAccept: _accept, onSignOut: widget.onSignOut),
    );
  }
}
