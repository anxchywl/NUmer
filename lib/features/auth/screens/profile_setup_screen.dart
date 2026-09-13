import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';
import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/data/auth_service.dart';
import 'package:numer_app/features/account/widgets/profile_form.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _focus = NumerSheetFocusMode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SheetFocusBuilder(focus: _focus, builder: _page);

  Widget _page(BuildContext context) {
    final auth = context.watch<AuthController>();

    if (auth.currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            color: colorScheme.surfaceContainerHigh,
            elevation: 8,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    NumerFocusFold(
                      hidden: _focus.hidesChrome,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: NumerSpace.xl),
                        child: Text(
                          AppLocalizations.of(context)!.completeProfileTitle,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    ProfileForm(
                      focusMode: _focus,
                      initialName:
                          (auth.profile?['profileName'] as String?) ??
                          (auth.profile?['displayName'] as String?) ??
                          (auth.currentUser?.displayName ?? ''),
                      initialContact:
                          auth.profile?['profileContact'] as String?,
                      autofocusName: true,
                      primaryButtonLabel: AppLocalizations.of(
                        context,
                      )!.completeSetupButton,
                      onSubmit: (data) async {
                        if (auth.currentUser == null) return;
                        await context.read<AppState>().saveProfile(
                          name: data.name,
                          goal: data.goal,
                          majorText: data.major,
                          contact: data.contact,
                          avatarIndex: data.avatarIndex,
                          avatarColorValue: data.avatarColorValue,
                        );
                        auth.applyLocalProfile(data.name);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
