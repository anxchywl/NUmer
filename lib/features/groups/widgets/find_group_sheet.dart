import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/links/invite_inbox.dart';
import 'package:numer_app/core/links/invite_link.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/sheet_bar.dart';
import 'package:numer_app/shared/widgets/sheet_frame.dart';

import '../data/group_service.dart';
import '../models/group.dart';
import 'form/group_field.dart';
import 'groups_page.dart';
import 'join_error_text.dart';
import 'public_group_row.dart';

const _searchDelay = Duration(milliseconds: 300);

// the sheet keeps this much while the search shortens the list
const _listHeight = 288.0;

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
  Timer? _delay;
  String _query = '';

  // one at a time, a second group would replace the first on this tab
  String? _joiningId;
  String? _joinError;

  @override
  void dispose() {
    _delay?.cancel();
    _field.dispose();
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
    FocusScope.of(context).unfocus();
    // the sheet can be closed before the answer comes
    final page = Navigator.of(context, rootNavigator: true).context;
    setState(() {
      _joiningId = group.id;
      _joinError = null;
    });
    try {
      await service.joinGroup(group.id);
      if (mounted) closeGroupsPage(context);
      if (page.mounted) showAppMessage(page, l10n.joinedSuccessfully);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _joinError = joinErrorText(l10n, error));
    } finally {
      if (mounted) setState(() => _joiningId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final error = _joinError;
    return SheetFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetBar(title: l10n.findPublicGroupHint, hasBack: false),
          const SizedBox(height: NumerSpace.md),
          TextField(
            controller: _field,
            style: context.text.heading.copyWith(fontWeight: FontWeight.w400),
            textInputAction: TextInputAction.search,
            decoration: groupFieldDecoration(
              context,
              hint: l10n.findGroupHint,
              icon: Icons.search,
              isOnSheet: true,
            ),
            onChanged: _search,
          ),
          if (error != null)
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
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _listHeight),
            child: StreamBuilder<List<Group>>(stream: _groups, builder: _found),
          ),
        ],
      ),
    );
  }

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
      return SizedBox(
        height: _listHeight,
        child: Center(
          child: Text(
            _query.isEmpty ? l10n.publicGroupsEmpty : l10n.noSearchResults,
            textAlign: TextAlign.center,
            style: context.text.heading,
          ),
        ),
      );
    }
    return Column(
      children: [
        for (final group in found)
          PublicGroupRow(
            key: ValueKey(group.id),
            group: group,
            isJoining: _joiningId == group.id,
            onJoin: () => _join(group),
          ),
      ],
    );
  }
}
