import 'package:numer_app/l10n/app_localizations.dart';

import 'grid/home_widget.dart';

String homeWidgetName(AppLocalizations l10n, HomeWidgetKind kind) =>
    switch (kind) {
      HomeWidgetKind.today => l10n.homeWidgetToday,
      HomeWidgetKind.habits => l10n.habitsNavLabel,
      HomeWidgetKind.upcoming => l10n.upcomingTitle,
      HomeWidgetKind.week => l10n.homeWidgetWeek,
      HomeWidgetKind.group => l10n.homeWidgetGroup,
      HomeWidgetKind.gpa => l10n.moduleGradusTitle,
      HomeWidgetKind.market => l10n.moduleMutoTitle,
    };

String homeWidgetDescription(AppLocalizations l10n, HomeWidgetKind kind) =>
    switch (kind) {
      HomeWidgetKind.today => l10n.homeWidgetTodayInfo,
      HomeWidgetKind.habits => l10n.homeWidgetHabitsInfo,
      HomeWidgetKind.upcoming => l10n.homeWidgetUpcomingInfo,
      HomeWidgetKind.week => l10n.homeWidgetWeekInfo,
      HomeWidgetKind.group => l10n.homeWidgetGroupInfo,
      HomeWidgetKind.gpa => l10n.homeWidgetGpaInfo,
      HomeWidgetKind.market => l10n.homeWidgetMarketInfo,
    };

String homeSizeName(AppLocalizations l10n, HomeWidgetSize size) =>
    switch (size) {
      HomeWidgetSize.small => l10n.homeSizeSmall,
      HomeWidgetSize.medium => l10n.homeSizeMedium,
      HomeWidgetSize.large => l10n.homeSizeLarge,
    };
