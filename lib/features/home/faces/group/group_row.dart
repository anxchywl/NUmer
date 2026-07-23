import 'package:flutter/material.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/spring_value.dart';
import 'package:numer_ui/numer_ui.dart';

import '../face_text.dart';
import '../home_face_frame.dart';
import 'group_face_data.dart';
import 'group_face_view.dart';
import 'group_text.dart';

const double _square = 48;

// a week that fills a square to the top, unless the leader did more
const _fullMinutes = 10 * 60;

const _fillOpacity = 0.3;

class GroupRow extends StatelessWidget {
  const GroupRow({super.key, required this.data});

  final GroupFaceData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final variant = Theme.of(context).colorScheme.onSurfaceVariant;
    final leader = data.mates.first.minutes;
    final full = leader > _fullMinutes ? leader : _fullMinutes;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NumerSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NumerSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FaceName(data.name, context.text.label),
                if (data.isFresh)
                  FaceLine(l10n.homeGroupNewWeek, _digits(context))
                else
                  GroupTotal(
                    data: data,
                    digits: _digits(context),
                    units: context.text.labelStrong.copyWith(color: variant),
                  ),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                for (final mate in data.row)
                  Expanded(
                    child: _Mate(
                      mate: mate,
                      share: mate.minutes / full,
                      showTime: !data.isFresh,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _digits(BuildContext context) => context.text.pageTitle.copyWith(
    color: Theme.of(context).colorScheme.onSurface,
  );
}

class _Mate extends StatelessWidget {
  const _Mate({
    required this.mate,
    required this.share,
    required this.showTime,
  });

  final GroupMate mate;
  final double share;
  final bool showTime;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      label: mateLabel(l10n, mate),
      child: HomeFaceBounce(
        child: Column(
          spacing: NumerSpace.xs,
          children: [
            _avatar(context, mateName(l10n, mate)),
            if (showTime)
              FaceLine(
                shortTime(l10n, mate),
                context.text.label.copyWith(fontWeight: FontWeight.w400),
                alignment: Alignment.center,
              ),
          ],
        ),
      ),
    );
  }

  Widget _avatar(BuildContext context, String name) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(NumerRadius.lg),
      child: ColoredBox(
        color: scheme.surfaceContainerHighest,
        child: SizedBox.square(
          dimension: _square,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SpringValue(
                value: share,
                builder: (_, value) => Align(
                  alignment: Alignment.bottomCenter,
                  child: FractionallySizedBox(
                    widthFactor: 1,
                    heightFactor: value.clamp(0, 1),
                    child: ColoredBox(
                      color: scheme.onSurfaceVariant.withValues(
                        alpha: _fillOpacity,
                      ),
                    ),
                  ),
                ),
              ),
              Text(
                name.characters.first.toUpperCase(),
                style: context.text.itemStrong,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
