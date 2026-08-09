import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'package:numer_app/l10n/app_localizations.dart';

class HabitReportSuccessView extends StatelessWidget {
  const HabitReportSuccessView({super.key, required this.filePath});

  final String? filePath;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final path = filePath;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.fileSavedSuccessfully,
          textAlign: TextAlign.center,
          style: context.text.item,
        ),
        const SizedBox(height: NumerSpace.lg),
        FilledButton.tonal(
          onPressed: path == null
              ? null
              : () =>
                    SharePlus.instance.share(ShareParams(files: [XFile(path)])),
          child: Text(l10n.shareFile),
        ),
      ],
    );
  }
}
