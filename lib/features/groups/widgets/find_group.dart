import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/links/invite_inbox.dart';
import 'package:numer_app/core/links/invite_link.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';

import '../data/group_service.dart';
import '../models/group.dart';
import '../screens/create_group_screen.dart';
import 'form/group_field.dart';
import 'group_button.dart';
import 'join_error_text.dart';
import 'public_group_card.dart';

const _searchDelay = Duration(milliseconds: 300);
const _tileGap = 14.0;

// create a group, or find one and join it
class FindGroup extends StatefulWidget {
  const FindGroup({super.key});

  @override
  State<FindGroup> createState() => _FindGroupState();
}

class _FindGroupState extends State<FindGroup> {
  late Stream<List<Group>> _groups = _watch();
  final _field = TextEditingController();
  Timer? _delay;
  String _query = '';

  // one at a time, a second group would replace the first on this tab
  String? _joiningId;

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
      _field.clear();
      FocusScope.of(context).unfocus();
      InviteInbox.instance.add(token);
      text = '';
    }
    _delay = Timer(_searchDelay, () {
      final query = text.trim();
      if (query == _query) return;
      _query = query;
      setState(() => _groups = _watch());
    });
  }

  void _create() {
    if (ModalRoute.of(context)?.isCurrent == false) return;
    Navigator.of(
      context,
      rootNavigator: true,
    ).push(MaterialPageRoute<void>(builder: (_) => const CreateGroupScreen()));
  }

  Future<void> _join(Group group) async {
    if (_joiningId != null) return;
    final l10n = AppLocalizations.of(context)!;
    final service = context.read<GroupService>();
    FocusScope.of(context).unfocus();
    // the tab can show the group before the answer comes and drop this widget
    final page = Navigator.of(context, rootNavigator: true).context;
    setState(() => _joiningId = group.id);
    try {
      await service.joinGroup(group.id);
      if (page.mounted) showAppMessage(page, l10n.joinedSuccessfully);
    } on Exception catch (error) {
      if (!mounted) return;
      showAppMessage(context, joinErrorText(l10n, error), isError: true);
    } finally {
      if (mounted) setState(() => _joiningId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: NumerSpace.xxl),
              Text(
                l10n.groupsEmpty,
                textAlign: TextAlign.center,
                style: context.text.heading,
              ),
              const SizedBox(height: 20),
              GroupButton(label: l10n.createGroup, onTap: _create),
              const SizedBox(height: NumerSpace.xl),
              TextField(
                controller: _field,
                style: context.text.heading.copyWith(
                  fontWeight: FontWeight.w400,
                ),
                textInputAction: TextInputAction.search,
                decoration: groupFieldDecoration(
                  context,
                  hint: l10n.findPublicGroupHint,
                  icon: Icons.search,
                ),
                onChanged: _search,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 20, bottom: NumerSpace.md),
                child: Semantics(
                  header: true,
                  child: Text(
                    _query.isEmpty ? l10n.publicGroups : l10n.searchResults,
                    style: context.text.heading,
                  ),
                ),
              ),
            ],
          ),
        ),
        StreamBuilder<List<Group>>(stream: _groups, builder: _found),
      ],
    );
  }

  Widget _found(BuildContext context, AsyncSnapshot<List<Group>> snapshot) {
    final l10n = AppLocalizations.of(context)!;
    if (snapshot.hasError) {
      return SliverToBoxAdapter(
        child: NumerErrorState(
          message: l10n.groupsLoadError,
          retryLabel: l10n.retry,
          onRetry: () => setState(() => _groups = _watch()),
        ),
      );
    }
    final found = snapshot.data;
    if (found == null) {
      return const SliverToBoxAdapter(child: NumerSkeleton());
    }
    if (found.isEmpty) {
      return SliverToBoxAdapter(
        child: NumerEmptyState(
          message: _query.isEmpty
              ? l10n.publicGroupsEmpty
              : l10n.noSearchResults,
        ),
      );
    }
    return SliverList.separated(
      itemCount: found.length,
      separatorBuilder: (_, _) => const SizedBox(height: _tileGap),
      itemBuilder: (_, index) {
        final group = found[index];
        return PublicGroupCard(
          key: ValueKey(group.id),
          group: group,
          isJoining: _joiningId == group.id,
          onJoin: () => _join(group),
        );
      },
    );
  }
}
