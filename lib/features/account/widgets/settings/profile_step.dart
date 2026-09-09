import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/features/auth/auth.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/focus_form.dart';
import 'package:numer_app/shared/widgets/sheet_bar.dart';

import '../../monster/monster_generator.dart';
import '../profile_fields.dart';

class ProfileStep extends StatefulWidget {
  const ProfileStep({super.key, required this.onSaved});

  final VoidCallback onSaved;

  @override
  State<ProfileStep> createState() => _ProfileStepState();
}

class _ProfileStepState extends State<ProfileStep> {
  final _form = GlobalKey<FormState>();
  final _focus = NumerSheetFocusMode();
  late final AppState _state = context.read<AppState>();
  late final _name = TextEditingController(text: _state.profileName);
  late final _major = TextEditingController(text: _state.major);
  late final _contact = TextEditingController(text: _state.profileContact);
  late final _goal = TextEditingController(text: _state.profileGoal);
  late int? _avatar = _state.profileAvatarIndex;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _name.addListener(_onName);
  }

  @override
  void dispose() {
    for (final field in [_name, _major, _contact, _goal]) {
      field.dispose();
    }
    _focus.dispose();
    super.dispose();
  }

  // the initials and the check follow it
  void _onName() => setState(() {});

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _isSaving = true);
    _focus.release();
    final name = _name.text.trim();
    context.read<AuthController>().updateDisplayName(name);
    await _state.saveProfile(
      name: name,
      majorText: _major.text,
      contact: _contact.text,
      goal: _goal.text,
      avatarIndex: _avatar,
      avatarColorValue: _state.profileAvatarColorValue,
    );
    if (mounted) widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canSave = _name.text.trim().isNotEmpty && !_isSaving;
    return FocusForm(
      focus: _focus,
      doneLabel: l10n.focusDone,
      bar: Padding(
        padding: const EdgeInsets.only(bottom: NumerSpace.md),
        child: SheetBar(
          title: l10n.profile,
          hasBack: false,
          actions: [
            SheetBarAction(
              icon: Icons.check_rounded,
              tooltip: l10n.save,
              onPressed: canSave ? _save : null,
            ),
          ],
        ),
      ),
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NumerFocusFold(
            hidden: _focus.hidesChrome,
            animateSize: false,
            child: Padding(
              padding: const EdgeInsets.only(bottom: NumerSpace.xl),
              child: MonsterGenerator(
                index: _avatar,
                name: _name.text,
                colorValue: _state.profileAvatarColorValue,
                onChanged: (index) => setState(() => _avatar = index),
              ),
            ),
          ),
          Form(
            key: _form,
            child: ProfileFields(
              name: _name,
              major: _major,
              contact: _contact,
              goal: _goal,
              autofocusName: false,
              focus: _focus,
              animateSize: false,
            ),
          ),
        ],
      ),
    );
  }
}
