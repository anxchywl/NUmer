import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/links/invite_inbox.dart';
import 'package:numer_app/core/links/invite_link.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/focus_form.dart';
import 'package:numer_app/shared/widgets/form_field.dart';
import 'package:numer_app/shared/widgets/sheet_bar.dart';
import 'package:numer_app/shared/widgets/sheet_frame.dart';
import 'package:numer_app/shared/widgets/sheet_morph.dart';

import '../data/group_service.dart';
import '../models/group.dart';
import 'group_arrival.dart';
import 'groups_page.dart';
import 'join_error_text.dart';
import 'public_group_row.dart';

const _searchDelay = Duration(milliseconds: 300);

// as high as its groups, at most this much of the screen
const _maxShare = 0.5;

Future<void> showFindGroupSheet(BuildContext context) =>
    showNumerFormSheet<void>(context, builder: (_) => const FindGroupSheet());

class FindGroupSheet extends StatefulWidget {
  const FindGroupSheet({super.key});

  @override
  State<FindGroupSheet> createState() => _FindGroupSheetState();
}

class _FindGroupSheetState extends State<FindGroupSheet> {
  late Stream<List<Group>> _groups = _watch();
  final _field = TextEditingController();
  final _focus = NumerSheetFocusMode();
  Timer? _delay;
  String _query = '';

  // one at a time, a second group would replace the first on this tab
  String? _joiningId;
  bool _hasJoined = false;
  String? _joinError;

  @override
  void dispose() {
    _delay?.cancel();
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  Stream<List<Group>> _watch() {
    final service = context.read<GroupService>();
    return _query.isEmpty
        ? service.watchPublicGroups()
        : service.searchGroups(_query);
  }

  void _search(String text) {
    _delay?.cancel();
    final token = inviteTokenIn(text);
    if (token != null) {
      // the invite opens in a sheet of its own
      closeGroupsPage(context);
      InviteInbox.instance.add(token);
      return;
    }
    _delay = Timer(_searchDelay, () {
      final query = text.trim();
      if (query == _query) return;
      _query = query;
      setState(() => _groups = _watch());
    });
  }

  Future<void> _join(Group group) async {
    if (_joiningId != null) return;
    final l10n = AppLocalizations.of(context)!;
    final service = context.read<GroupService>();
    _focus.release();
    // the sheet can be closed before the answer comes
    final page = Navigator.of(context, rootNavigator: true).context;
    setState(() {
      _joiningId = group.id;
      _joinError = null;
    });
    try {
      await service.joinGroup(group.id);
      if (!mounted || !(ModalRoute.of(context)?.isActive ?? false)) {
        if (page.mounted) showAppMessage(page, l10n.joinedSuccessfully);
        return;
      }
      unawaited(HapticFeedback.mediumImpact());
      setState(() => _hasJoined = true);
      await Future<void>.delayed(joinedHold);
      if (mounted) closeGroupsPage(context);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _joiningId = null;
        _joinError = joinErrorText(l10n, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final height = MediaQuery.sizeOf(context).height * _maxShare;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight:
            height -
            kMinInteractiveDimension +
            MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SheetMorph(
        child: SheetFrame(
          child: FocusForm(
            focus: _focus,
            doneLabel: l10n.focusDone,
            bar: Padding(
              padding: const EdgeInsets.only(bottom: NumerSpace.md),
              child: SheetBar(title: l10n.findPublicGroupHint, hasBack: false),
            ),
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _searchField(l10n),
                // kept, so the groups are there once the keyboard leaves
                Offstage(offstage: _focus.hidesChrome, child: _results()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _searchField(AppLocalizations l10n) => TextField(
    controller: _field,
    focusNode: _focus.nodeFor('search'),
    style: context.text.heading.copyWith(fontWeight: FontWeight.w400),
    textInputAction: TextInputAction.search,
    onEditingComplete: _focus.release,
    decoration: formFieldDecoration(
      context,
      hint: l10n.findGroupHint,
      icon: Icons.search,
      isOnSheet: true,
    ),
    onChanged: _search,
  );

  Widget _results() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (_joinError case final error?)
        Padding(
          padding: const EdgeInsets.only(top: NumerSpace.md),
          child: Semantics(
            liveRegion: true,
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: context.text.label.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ),
      const SizedBox(height: NumerSpace.sm),
      StreamBuilder<List<Group>>(stream: _groups, builder: _found),
    ],
  );

  Widget _found(BuildContext context, AsyncSnapshot<List<Group>> snapshot) {
    final l10n = AppLocalizations.of(context)!;
    if (snapshot.hasError) {
      return NumerErrorState(
        message: l10n.groupsLoadError,
        retryLabel: l10n.retry,
        onRetry: () => setState(() => _groups = _watch()),
      );
    }
    final found = snapshot.data;
    if (found == null) return const NumerSkeleton();
    if (found.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: NumerSpace.xxl),
        child: Text(
          _query.isEmpty ? l10n.publicGroupsEmpty : l10n.noSearchResults,
          textAlign: TextAlign.center,
          style: context.text.heading,
        ),
      );
    }
    return Column(
      children: [
        for (final group in found)
          PublicGroupRow(
            key: ValueKey(group.id),
            group: group,
            isJoining: _joiningId == group.id && !_hasJoined,
            isJoined: _joiningId == group.id && _hasJoined,
            onJoin: () => _join(group),
          ),
      ],
    );
  }
}
