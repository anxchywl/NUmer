import 'package:flutter/material.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/duration_format.dart';
import 'package:numer_ui/numer_ui.dart';

import '../../grid/home_widget.dart';
import '../face_text.dart';
import '../home_face_frame.dart';
import 'group_face_data.dart';
import 'group_face_skeleton.dart';
import 'group_podium.dart';
import 'group_row.dart';
import 'group_text.dart';

class GroupFaceView extends StatelessWidget {
  const GroupFaceView({
    super.key,
    required this.size,
    required this.data,
    this.onOpen,
    this.nudged = false,
    this.onNudge,
  });

  final HomeWidgetSize size;
  final GroupFaceData data;
  final VoidCallback? onOpen;

  // the member was nudged within the cooldown
  final bool nudged;
  final VoidCallback? onNudge;

  @override
  Widget build(BuildContext context) => HomeFaceFrame(
    size: size,
    onTap: onOpen,
    child: switch (data.status) {
      GroupFaceStatus.ready => switch (size) {
        HomeWidgetSize.small => _Small(data: data),
        HomeWidgetSize.medium => GroupRow(data: data),
        HomeWidgetSize.large => GroupPodium(
          data: data,
          nudged: nudged,
          onNudge: onNudge,
        ),
      },
      GroupFaceStatus.loading => GroupFaceSkeleton(size: size, name: data.name),
      _ => _Message(data: data),
    },
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.data});

  final GroupFaceData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final message = switch (data.status) {
      GroupFaceStatus.none => l10n.homeGroupEmpty,
      GroupFaceStatus.unavailable => l10n.homeGroupUnavailable,
      _ => null,
    };
    return Padding(
      padding: const EdgeInsets.all(NumerSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FaceName(
            data.name.isEmpty ? l10n.homeGroupTitle : data.name,
            context.text.label,
          ),
          if (message != null)
            Expanded(
              child: FaceBlock(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: NumerSpace.xs,
                  children: [
                    Text(message, style: context.text.item),
                    if (data.status == GroupFaceStatus.none)
                      Text(
                        l10n.homeGroupEmptyHint,
                        style: context.text.label.copyWith(
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Small extends StatelessWidget {
  const _Small({required this.data});

  final GroupFaceData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final note = data.isFresh ? l10n.homeGroupNobodyYet : gapText(l10n, data);
    return Padding(
      padding: const EdgeInsets.all(NumerSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FaceName(data.name, context.text.label),
          Expanded(
            child: FaceBlock(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _place(context, l10n),
                  Text(
                    note,
                    style: context.text.label.copyWith(
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _place(BuildContext context, AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    if (data.isFresh) {
      return FaceLine(
        l10n.homeGroupNewWeek,
        context.text.figure.copyWith(color: scheme.primary),
      );
    }
    final rank = data.you.rank;
    if (rank == null) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: BigDuration(
          formatDuration(l10n, data.you.seconds),
          digits: context.text.figureLarge.copyWith(color: scheme.primary),
          units: context.text.figure.copyWith(color: scheme.onSurfaceVariant),
        ),
      );
    }
    return Text.rich(
      TextSpan(
        text: '$rank',
        style: context.text.figureLarge.copyWith(color: scheme.primary),
        children: [
          TextSpan(
            text: rankSuffix(l10n, rank),
            style: context.text.figure.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

// the hours of the whole group this week
class GroupTotal extends StatelessWidget {
  const GroupTotal({
    super.key,
    required this.data,
    required this.digits,
    required this.units,
  });

  final GroupFaceData data;
  final TextStyle digits;
  final TextStyle units;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: NumerSpace.sm,
        children: [
          BigDuration(
            formatDuration(l10n, data.totalSeconds),
            digits: digits,
            units: units,
          ),
          Text(
            l10n.homeGroupThisWeek,
            style: context.text.label.copyWith(fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }
}
