import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/rolling_text.dart';

import '../widgets/settings/alerts_step.dart';
import '../widgets/settings/data_step.dart';
import '../widgets/settings/look_steps.dart';
import '../widgets/settings/settings_sheet.dart';
import '../widgets/settings/settings_step.dart';
import '../widgets/universal_avatar.dart';

const _maxTitleScale = 1.3;
const _avatarSize = 72.0;
const _rowHeight = 76.0;

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  PackageInfo? _info;

  @override
  void initState() {
    super.initState();
    _loadInfo();
  }

  Future<void> _loadInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) setState(() => _info = info);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final uid = context.watch<AuthController>().currentUser?.uid;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // scrolls away with the page
          SliverAppBar(
            titleSpacing: 0,
            title: MediaQuery.withClampedTextScaling(
              maxScaleFactor: _maxTitleScale,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.settingsTitle, style: context.text.pageTitle),
              ),
            ),
          ),
          if (uid == null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text(l10n.pleaseSignInToViewAccount)),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                NumerSpace.lg,
                NumerSpace.lg,
                NumerSpace.lg,
                MediaQuery.paddingOf(context).bottom + NumerSpace.xl,
              ),
              sliver: SliverList.list(
                children: [
                  const _Identity(),
                  const SizedBox(height: NumerSpace.lg),
                  ..._rows(l10n, uid),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _rows(AppLocalizations l10n, String uid) {
    final state = context.watch<AppState>();
    final isReady =
        context.watch<AuthController>().isProfileReady && state.isLoaded;
    VoidCallback open(SettingsStep step) =>
        () => showSettingsSheet(context, step: step, uid: uid, info: _info);
    return [
      _Row(
        title: l10n.profile,
        value: state.major ?? '',
        // what is not here yet would be saved as empty
        onTap: isReady ? open(SettingsStep.profile) : null,
      ),
      _Row(
        title: l10n.appearance,
        value: themeLabel(l10n, state.themeMode),
        onTap: open(SettingsStep.look),
      ),
      _Row(
        title: l10n.notificationsTitle,
        value: watchAlertsLabel(context, uid),
        onTap: open(SettingsStep.alerts),
      ),
      _Row(
        title: l10n.data,
        value: watchSyncLabel(context),
        onTap: open(SettingsStep.data),
      ),
      _Row(
        title: l10n.aboutTitle,
        value: _info?.version ?? '',
        onTap: open(SettingsStep.about),
      ),
    ];
  }
}

class _Identity extends StatelessWidget {
  const _Identity();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final auth = context.watch<AuthController>();
    final own = state.profileName?.trim() ?? '';
    final name = own.isNotEmpty
        ? own
        : (auth.profile?['displayName'] as String? ??
                  auth.currentUser?.displayName ??
                  '')
              .trim();
    final login =
        auth.profile?['login'] as String? ?? auth.currentUser?.email ?? '';
    return Row(
      spacing: NumerSpace.lg,
      children: [
        UniversalAvatar(
          name: name,
          avatarIndex: state.profileAvatarIndex,
          avatarColorValue: state.profileAvatarColorValue,
          avatarImageBytes: state.profileAvatarImage,
          size: _avatarSize,
          isLive: true,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: context.text.figureSmall),
              Text(login, style: context.text.label),
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.title, required this.value, required this.onTap});

  final String title;

  // null while it is on its way
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final style = context.text.itemStrong.copyWith(color: accent);
    return NumerPressable(
      style: NumerPressStyle.tile,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _rowHeight),
        child: Row(
          spacing: NumerSpace.md,
          children: [
            Expanded(
              flex: 3,
              child: Text(title, style: context.text.figureSmall),
            ),
            Expanded(
              flex: 2,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: value == null
                    ? DefaultTextStyle(
                        style: style,
                        child: NumerButtonChild(
                          label: '',
                          loading: true,
                          loadingHint: AppLocalizations.of(context)!.syncing,
                        ),
                      )
                    : RollingText(value!, style: style),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
