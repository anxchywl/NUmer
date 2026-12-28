import 'dart:async';

import 'package:flutter/material.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';
import 'package:numer_ui/numer_ui.dart';

import '../monster/monster_generator.dart';
import '../monster/monster_index.dart';
import 'major_field.dart';
import 'profile_fields.dart';

class ProfileFormData {
  const ProfileFormData({
    required this.name,
    this.major,
    this.goal,
    this.contact,
    this.avatarIndex,
    this.avatarColorValue,
  });

  final String name;
  final String? major;
  final String? goal;
  final String? contact;
  final int? avatarIndex;
  final int? avatarColorValue;
}

class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    required this.initialName,
    this.initialMajor,
    this.initialContact,
    this.initialGoal,
    this.initialAvatarIndex,
    this.initialAvatarColorValue,
    required this.primaryButtonLabel,
    required this.onSubmit,
    this.autofocusName = false,
    this.hasGoal = true,
    this.isOnSheet = true,
    this.focusMode,
  });

  final String initialName;
  final String? initialMajor;
  final String? initialContact;
  final String? initialGoal;
  final int? initialAvatarIndex;
  final int? initialAvatarColorValue;
  final String primaryButtonLabel;
  final Future<void> Function(ProfileFormData data) onSubmit;
  final bool autofocusName;

  // without it the goal is kept as it was
  final bool hasGoal;
  final bool isOnSheet;

  // set when the form sits in a dialog, null on a full screen
  final NumerSheetFocusMode? focusMode;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final MajorController _majorCtrl;
  late final TextEditingController _contactCtrl;
  late final TextEditingController _goalCtrl;

  late final int _longestStreak = longestStreak(
    LocalDatabase.instance.activeDays(),
  );
  int? _avatarIndex;
  int? _avatarColorValue;
  bool _saving = false;
  bool _saved = false;
  Timer? _savedTimer;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName);
    _majorCtrl = MajorController(major: widget.initialMajor);
    _contactCtrl = TextEditingController(text: widget.initialContact ?? '');
    _goalCtrl = TextEditingController(text: widget.initialGoal ?? '');
    // nobody starts without a character
    _avatarIndex = widget.initialAvatarIndex ?? generateAvatarIndex();
    _avatarColorValue = widget.initialAvatarColorValue;

    _nameCtrl.addListener(_handleFieldChange);
    _majorCtrl.addListener(_handleFieldChange);
    _contactCtrl.addListener(_handleFieldChange);
    _goalCtrl.addListener(_handleFieldChange);
  }

  @override
  void didUpdateWidget(covariant ProfileForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialName != widget.initialName &&
        widget.initialName != _nameCtrl.text) {
      _nameCtrl.text = widget.initialName;
    }
    if (oldWidget.initialMajor != widget.initialMajor &&
        widget.initialMajor != _majorCtrl.chosen) {
      _majorCtrl.choose(widget.initialMajor ?? '');
    }
    if (oldWidget.initialContact != widget.initialContact &&
        widget.initialContact != _contactCtrl.text) {
      _contactCtrl.text = widget.initialContact ?? '';
    }
    if (oldWidget.initialGoal != widget.initialGoal &&
        widget.initialGoal != _goalCtrl.text) {
      _goalCtrl.text = widget.initialGoal ?? '';
    }
    if (oldWidget.initialAvatarIndex != widget.initialAvatarIndex) {
      setState(() {
        _avatarIndex = widget.initialAvatarIndex ?? _avatarIndex;
      });
    }
    if (oldWidget.initialAvatarColorValue != widget.initialAvatarColorValue) {
      setState(() {
        _avatarColorValue = widget.initialAvatarColorValue;
      });
    }
  }

  @override
  void dispose() {
    _savedTimer?.cancel();
    _nameCtrl
      ..removeListener(_handleFieldChange)
      ..dispose();
    _majorCtrl
      ..removeListener(_handleFieldChange)
      ..dispose();
    _contactCtrl
      ..removeListener(_handleFieldChange)
      ..dispose();
    _goalCtrl
      ..removeListener(_handleFieldChange)
      ..dispose();
    super.dispose();
  }

  void _handleFieldChange() {
    if (mounted) setState(() {});
  }

  bool get _isNameValid => _nameCtrl.text.trim().isNotEmpty;

  Future<void> _submit() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _saved = false;
    });

    final data = ProfileFormData(
      name: _nameCtrl.text.trim(),
      major: _majorCtrl.chosen.isEmpty ? null : _majorCtrl.chosen,
      contact: _contactCtrl.text.trim().isEmpty
          ? null
          : _contactCtrl.text.trim(),
      goal: _goalCtrl.text.trim().isEmpty ? null : _goalCtrl.text.trim(),
      avatarIndex: _avatarIndex,
      avatarColorValue: _avatarColorValue,
    );

    try {
      await widget.onSubmit(data);
    } catch (err) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAppMessage(
        context,
        AppLocalizations.of(context)!.couldNotSaveProfile,
        isError: true,
      );
      return;
    }

    if (!mounted) return;
    setState(() {
      _saving = false;
      _saved = true;
    });
    _savedTimer?.cancel();
    _savedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _saved = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _folded(
          Padding(
            padding: const EdgeInsets.only(bottom: NumerSpace.xl),
            child: MonsterGenerator(
              index: _avatarIndex,
              name: _nameCtrl.text,
              colorValue: _avatarColorValue,
              longestStreak: _longestStreak,
              onChanged: (index) => setState(() => _avatarIndex = index),
            ),
          ),
        ),
        Form(
          key: _formKey,
          child: ProfileFields(
            name: _nameCtrl,
            major: _majorCtrl,
            contact: _contactCtrl,
            goal: widget.hasGoal ? _goalCtrl : null,
            focus: widget.focusMode,
            autofocusName: widget.autofocusName,
            isOnSheet: widget.isOnSheet,
          ),
        ),
        const SizedBox(height: 24),
        _buildActions(),
      ],
    );
  }

  Widget _folded(Widget child) {
    final focus = widget.focusMode;
    if (focus == null) return child;
    return NumerFocusFold(hidden: focus.hidesChrome, child: child);
  }

  Widget _buildActions() {
    final button = FilledButton(
      onPressed: _isNameValid && !_saving ? _submit : null,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: _buildButtonChild(),
      ),
    );
    final focus = widget.focusMode;
    if (focus == null) return button;
    return SheetDoneActions(focus: focus, actions: button);
  }

  Widget _buildButtonChild() {
    if (_saved) {
      return Row(
        key: const ValueKey('saved'),
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_outline, size: 20),
          const SizedBox(width: 8),
          Text(AppLocalizations.of(context)!.saved),
        ],
      );
    }
    return NumerButtonChild(
      key: const ValueKey('label'),
      label: widget.primaryButtonLabel,
      loading: _saving,
      loadingHint: AppLocalizations.of(context)!.loadingHint,
    );
  }
}
