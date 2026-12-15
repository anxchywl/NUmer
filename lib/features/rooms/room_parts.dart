import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/links/open_outside.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/tab_bar_clearance.dart';

const roomsSide = 18.0;

const _libraryUrl = 'https://nu-kz.libcal.com/spaces';
const _single = '$_libraryUrl?lid=3244&gid=6644';
const _group = '$_libraryUrl?lid=3148&gid=6653';

typedef LinkOpener = Future<bool> Function(Uri url);

// a site that does not open says so
Future<void> openSite(
  BuildContext context,
  String url, {
  LinkOpener open = openOutside,
}) async {
  final failed = AppLocalizations.of(context)!.roomsOpenFailed;
  if (await open(Uri.parse(url)) || !context.mounted) return;
  showNumerMessage(context, failed, isError: true);
}

// a line on the background, like a course in Study
class RoomLine extends StatelessWidget {
  const RoomLine({
    super.key,
    required this.title,
    this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NumerPressable(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: roomsSide,
        vertical: NumerSpace.md,
      ),
      child: Row(
        spacing: NumerSpace.md,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.heading),
                if (subtitle case final subtitle?)
                  Text(
                    subtitle,
                    style: context.text.label.copyWith(
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
          ),
          Flexible(child: trailing),
        ],
      ),
    ),
  );
}

// green knows of classes only, a booking stays unseen
class RoomState extends StatelessWidget {
  const RoomState(
    this.text, {
    super.key,
    required this.isQuiet,
    required this.hasColor,
  });

  final String text;
  final bool isQuiet;
  final bool hasColor;

  @override
  Widget build(BuildContext context) => NumerStatusLabel(
    text,
    tone: !hasColor
        ? NumerStatusTone.neutral
        : isQuiet
        ? NumerStatusTone.positive
        : NumerStatusTone.negative,
  );
}

class RoomArrow extends StatelessWidget {
  const RoomArrow({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerEnd,
    heightFactor: 1,
    child: Icon(
      Icons.chevron_right_rounded,
      color: Theme.of(context).colorScheme.primary,
    ),
  );
}

class RoomHeading extends StatelessWidget {
  const RoomHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      roomsSide,
      NumerSpace.xl,
      roomsSide,
      NumerSpace.xs,
    ),
    child: Text(
      text,
      style: context.text.labelStrong.copyWith(color: context.text.meta.color),
    ),
  );
}

class RoomNote extends StatelessWidget {
  const RoomNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(roomsSide, NumerSpace.xl, roomsSide, 0),
    child: Text(text, textAlign: TextAlign.center, style: context.text.meta),
  );
}

// says where the page has its facts from, at the bottom also under a short list
class RoomsFoot extends StatelessWidget {
  const RoomsFoot(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => SliverFillRemaining(
    hasScrollBody: false,
    child: Padding(
      padding: EdgeInsets.only(bottom: tabBarClearance(context)),
      child: Align(alignment: Alignment.bottomCenter, child: RoomNote(text)),
    ),
  );
}

// stands in place of the rooms on a day without a timetable
class RoomsPlain extends StatelessWidget {
  const RoomsPlain(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: NumerSpace.xxl,
      vertical: NumerSpace.xxxl,
    ),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: context.text.item.copyWith(color: context.text.meta.color),
    ),
  );
}

// its rooms are booked at once on its own site, so only the way there is shown
class LibraryRooms extends StatelessWidget {
  const LibraryRooms({super.key, this.open = openOutside});

  final LinkOpener open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: NumerSpace.lg),
        RoomLine(
          title: l10n.roomsLibraryOne,
          subtitle: l10n.roomsLibraryOnePlace,
          trailing: const RoomArrow(),
          onTap: () => openSite(context, _single, open: open),
        ),
        RoomLine(
          title: l10n.roomsLibraryGroup,
          subtitle: l10n.roomsLibraryGroupPlace,
          trailing: const RoomArrow(),
          onTap: () => openSite(context, _group, open: open),
        ),
      ],
    );
  }
}
