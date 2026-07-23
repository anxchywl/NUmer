import 'package:flutter/material.dart';
import 'package:numer_app/features/groups/groups.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';
import 'package:numer_app/shared/widgets/spring_value.dart';
import 'package:numer_ui/numer_ui.dart';

import '../face_text.dart';
import '../home_face_frame.dart';
import 'group_face_data.dart';
import 'group_face_view.dart';
import 'group_text.dart';

const double _minimumBar = 6;

// leaves the group name some room whatever the language
const double _maximumTotal = 224;

// below this a bar has no room for its place
const double _numberedBar = 30;

class GroupPodium extends StatelessWidget {
  const GroupPodium({
    super.key,
    required this.data,
    required this.nudged,
    required this.onNudge,
  });

  final GroupFaceData data;
  final bool nudged;
  final VoidCallback? onNudge;

  @override
  Widget build(BuildContext context) {
    final below = data.below;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NumerSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _inset(_header(context)),
          const SizedBox(height: NumerSpace.lg),
          Expanded(child: _inset(_places())),
          if (below.isNotEmpty) ...[
            const SizedBox(height: NumerSpace.md),
            _inset(
              Divider(
                height: 1,
                thickness: 1,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            const SizedBox(height: NumerSpace.sm),
            for (final mate in below)
              _Below(
                mate: mate,
                nudged: nudged,
                onNudge: onNudge,
                showNudge: mate.id == data.nudgeable?.id,
              ),
          ],
        ],
      ),
    );
  }

  Widget _inset(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
    child: child,
  );

  Widget _header(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: NumerSpace.md,
      children: [
        Expanded(child: FaceName(data.name, context.text.label)),
        if (data.isFresh)
          Text(l10n.homeGroupNewWeek, style: context.text.itemStrong)
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maximumTotal),
            child: GroupTotal(
              data: data,
              digits: context.text.itemStrong,
              units: context.text.itemStrong,
            ),
          ),
      ],
    );
  }

  Widget _places() {
    final top = data.mates.first.minutes;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NumerSpace.md,
      children: [
        for (final mate in data.podium)
          Expanded(
            child: _Place(mate: mate, share: top == 0 ? 0 : mate.minutes / top),
          ),
      ],
    );
  }
}

class _Place extends StatelessWidget {
  const _Place({required this.mate, required this.share});

  final GroupMate mate;
  final double share;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = mate.isYou
        ? context.text.labelStrong
        : context.text.label.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          );
    return Semantics(
      container: true,
      label: mateLabel(l10n, mate),
      child: HomeFaceBounce(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => SpringValue(
                  value: share,
                  builder: (context, value) =>
                      _bar(context, value.clamp(0, 1) * box.maxHeight),
                ),
              ),
            ),
            const SizedBox(height: NumerSpace.xs),
            FaceName(mateName(l10n, mate), style, textAlign: TextAlign.center),
            FaceLine(
              formatDuration(l10n, mate.seconds),
              context.text.label.copyWith(fontWeight: FontWeight.w400),
              alignment: Alignment.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(BuildContext context, double height) {
    final scheme = Theme.of(context).colorScheme;
    final shown = height < _minimumBar ? _minimumBar : height;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: shown,
        width: double.infinity,
        alignment: Alignment.topCenter,
        padding: const EdgeInsets.only(top: _minimumBar),
        decoration: BoxDecoration(
          color: mate.isYou
              ? scheme.primaryContainer
              : scheme.surfaceContainerHigh,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(NumerRadius.md),
            bottom: Radius.circular(NumerSpace.xs),
          ),
        ),
        child: shown < _numberedBar
            ? null
            : Text(
                '${mate.rank}',
                style: context.text.labelStrong.copyWith(
                  color: mate.isYou
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
              ),
      ),
    );
  }
}

class _Below extends StatelessWidget {
  const _Below({
    required this.mate,
    required this.showNudge,
    required this.nudged,
    required this.onNudge,
  });

  static const double _height = 52;

  final GroupMate mate;
  final bool showNudge;
  final bool nudged;
  final VoidCallback? onNudge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = mateName(l10n, mate);
    final quietDays = mate.quietDays;
    return Padding(
      // the finger is drawn at the padding line, its target reaches past it
      padding: EdgeInsetsDirectional.only(
        start: NumerSpace.lg,
        end: showNudge ? NumerSpace.lg - NudgeButton.overhang : NumerSpace.lg,
      ),
      child: SizedBox(
        height: _height,
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                container: true,
                label: mateLabel(l10n, mate),
                child: HomeFaceBounce(
                  child: Row(
                    spacing: NumerSpace.md,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FaceName(
                              name,
                              mate.isYou
                                  ? context.text.itemStrong
                                  : context.text.item,
                            ),
                            if (showNudge)
                              FaceLine(
                                quietDays == null
                                    ? formatDuration(l10n, 0)
                                    : l10n.homeGroupQuiet(quietDays),
                                context.text.label.copyWith(
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (!showNudge)
                        Text(
                          formatDuration(l10n, mate.seconds),
                          style: context.text.item.copyWith(
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (showNudge)
              NudgeButton(
                key: ValueKey(mate.id),
                name: name,
                nudged: nudged,
                onTap: onNudge,
              ),
          ],
        ),
      ),
    );
  }
}
