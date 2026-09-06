import 'package:numer_app/l10n/app_localizations.dart';

import '../../models/group.dart';

String visibilityLabel(AppLocalizations l10n, GroupVisibility visibility) =>
    switch (visibility) {
      GroupVisibility.public => l10n.public,
      GroupVisibility.private => l10n.private,
    };
