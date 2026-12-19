import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/l10n/app_localizations.dart';

const _iconSize = 84.0;
const _iconAsset = 'assets/icon/app_icon.png';

class AuthBrand extends StatelessWidget {
  const AuthBrand({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final pixels = (_iconSize * MediaQuery.devicePixelRatioOf(context)).round();
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(NumerRadius.xl),
          child: Image.asset(
            _iconAsset,
            width: _iconSize,
            height: _iconSize,
            cacheWidth: pixels,
            excludeFromSemantics: true,
          ),
        ),
        const SizedBox(height: NumerSpace.lg),
        Text(
          'NUmer',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: NumerSpace.xs),
        Text(
          l10n.loginSubtitle,
          textAlign: TextAlign.center,
          style: context.text.meta,
        ),
      ],
    );
  }
}
