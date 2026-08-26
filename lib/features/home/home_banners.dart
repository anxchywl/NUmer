import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/data/sync_service.dart';
import 'package:numer_app/features/courses/courses.dart';
import 'package:numer_app/features/sessions/sessions.dart';
import 'package:numer_app/features/study/study.dart';
import 'package:numer_app/l10n/app_localizations.dart';

// what stands between the header and the grid, usually nothing
class HomeBanners extends StatelessWidget {
  const HomeBanners({
    super.key,
    required this.sideInset,
    this.allowsPrompts = true,
  });

  final double sideInset;

  // false while the picture or the tour is up, a sheet would land on them
  final bool allowsPrompts;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _SyncLine(sideInset: sideInset),
      if (allowsPrompts)
        FirstRunCreditsGate(next: (course) => CourseSheet(course: course)),
      const AutoFinishWatcher(),
      ActiveSessionBar(onOpen: openCourseSheet, sideInset: sideInset),
    ],
  );
}

class _SyncLine extends StatelessWidget {
  const _SyncLine({required this.sideInset});

  final double sideInset;

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<SyncService>();
    final l10n = AppLocalizations.of(context)!;
    // a failed sync also reports offline
    final message = switch (sync) {
      _ when sync.lastError != null => l10n.homeSyncFailed,
      _ when sync.status == SyncStatus.offline => l10n.homeOffline,
      _ when sync.hasParkedRecords => l10n.homeSyncParked,
      _ => null,
    };
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: sideInset,
        vertical: NumerSpace.sm,
      ),
      child: Text(message, style: context.text.meta),
    );
  }
}
