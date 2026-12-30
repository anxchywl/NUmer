import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:numer_ui/numer_ui.dart';

import 'package:numer_app/core/data/calendar_days.dart';
import 'package:numer_app/core/data/storage/local_database.dart';
import 'package:numer_app/l10n/app_localizations.dart';
import 'package:numer_app/shared/widgets/app_toast.dart';
import 'package:numer_app/shared/widgets/sheet_focus.dart';
import 'package:numer_app/shared/widgets/step_dots.dart';

import '../../data/profile_name.dart';
import '../../monster/monster_index.dart';
import '../../monster/monster_stage.dart';
import '../major_field.dart';
import '../profile_fields.dart';
import 'setup_step.dart';

const _steps = 3;
const _smallCharacter = 132.0;
const _swipe = 300.0;

// how far a step travels, as a part of the page
const _travel = 0.2;

class ProfileSetupData {
  const ProfileSetupData({
    required this.name,
    required this.avatarIndex,
    this.major,
    this.contact,
  });

  final String name;
  final int avatarIndex;
  final String? major;
  final String? contact;
}

// a new account answers one question at a time: who, what, and the last bit
class ProfileSetupSteps extends StatefulWidget {
  const ProfileSetupSteps({
    super.key,
    required this.name,
    this.major,
    this.contact,
    required this.checks,
    required this.canFinish,
    required this.onFinish,
    required this.onSignOut,
  });

  final String name;
  final String? major;
  final String? contact;

  // what has to be agreed to, null when that is done
  final Widget? checks;
  final bool canFinish;
  final Future<void> Function(ProfileSetupData data) onFinish;
  final VoidCallback onSignOut;

  @override
  State<ProfileSetupSteps> createState() => _ProfileSetupStepsState();
}

class _ProfileSetupStepsState extends State<ProfileSetupSteps> {
  final _focus = NumerSheetFocusMode();
  late final _name = TextEditingController(text: widget.name);
  late final _major = MajorController(major: widget.major);
  late final _contact = TextEditingController(text: widget.contact);
  late final _majorNode = _focus.nodeFor('major');
  final int _longestStreak = longestStreak(LocalDatabase.instance.activeDays());
  int _avatar = generateAvatarIndex();
  int _step = 0;
  bool _isForward = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _name.addListener(_refresh);
    _majorNode.addListener(_settleMajor);
  }

  @override
  void dispose() {
    _majorNode.removeListener(_settleMajor);
    _focus.dispose();
    _name.dispose();
    _major.dispose();
    _contact.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  void _settleMajor() {
    if (!_majorNode.hasFocus) _major.settle();
  }

  bool _hasName(AppLocalizations l10n) =>
      profileNameError(l10n, _name.text) == null;

  void _goTo(int step) {
    if (_isSaving || step < 0 || step >= _steps) return;
    if (step > 0 && !_hasName(AppLocalizations.of(context)!)) return;
    _focus.release();
    setState(() {
      _isForward = step > _step;
      _step = step;
    });
  }

  void _swiped(DragEndDetails details) {
    final speed = details.primaryVelocity ?? 0;
    if (_focus.isTyping || speed.abs() < _swipe) return;
    _goTo(speed < 0 ? _step + 1 : _step - 1);
  }

  Future<void> _finish() async {
    String? given(String text) => text.trim().isEmpty ? null : text.trim();
    setState(() => _isSaving = true);
    try {
      await widget.onFinish(
        ProfileSetupData(
          name: _name.text.trim(),
          avatarIndex: _avatar,
          major: given(_major.chosen),
          contact: given(_contact.text),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      showAppMessage(
        context,
        AppLocalizations.of(context)!.couldNotSaveProfile,
        isError: true,
      );
    }
    if (mounted) setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _step == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _goTo(_step - 1);
    },
    child: SheetFocusBuilder(focus: _focus, builder: _page),
  );

  Widget _page(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _header(context, l10n),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragEnd: _swiped,
                child: _moving(context, _content(l10n)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                NumerSpace.lg,
                0,
                NumerSpace.lg,
                NumerSpace.lg,
              ),
              child: SheetDoneActions(focus: _focus, actions: _action(l10n)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: NumerSpace.xs),
    child: SizedBox(
      height: kToolbarHeight,
      child: Row(
        children: [
          if (_step > 0)
            IconButton(
              tooltip: l10n.tourPrevious,
              onPressed: () => _goTo(_step - 1),
              icon: const Icon(Icons.arrow_back_rounded),
            )
          else
            const SizedBox(width: kMinInteractiveDimension),
          Expanded(
            child: Semantics(
              container: true,
              liveRegion: true,
              label: l10n.tourStep(_step + 1, _steps),
              child: StepDots(
                step: _step,
                count: _steps,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.signOut,
            onPressed: widget.onSignOut,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
    ),
  );

  // the next step comes from the side it lies on, the old one leaves to the other
  Widget _moving(BuildContext context, Widget step) {
    final side = _isForward ? _travel : -_travel;
    return AnimatedSwitcher(
      duration: NumerMotion.of(context, NumerMotion.slow),
      switchInCurve: NumerMotion.enter,
      switchOutCurve: NumerMotion.enter.flipped,
      layoutBuilder: (current, old) =>
          Stack(fit: StackFit.expand, children: [...old, ?current]),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: Offset(child.key == step.key ? side : -side, 0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: step,
    );
  }

  Widget _content(AppLocalizations l10n) => SetupStep(
    key: ValueKey(_step),
    focus: _focus,
    children: switch (_step) {
      0 => [
        _folded(SetupQuestion(l10n.setupWho)),
        _folded(
          SetupCharacter(
            index: _avatar,
            longestStreak: _longestStreak,
            onChanged: (index) => setState(() => _avatar = index),
          ),
        ),
        SetupName(controller: _name, node: _focus.nodeFor('name')),
      ],
      1 => [
        _folded(SetupQuestion(l10n.setupStudy)),
        MajorField(
          controller: _major,
          focusNode: _majorNode,
          onChosen: _focus.release,
          onSubmitted: _focus.release,
          isOnSheet: false,
        ),
      ],
      _ => [
        _folded(
          Padding(
            padding: const EdgeInsets.only(bottom: NumerSpace.xl),
            child: ExcludeSemantics(
              child: MonsterStage(index: _avatar, size: _smallCharacter),
            ),
          ),
        ),
        _folded(SetupQuestion(l10n.setupLast)),
        NumerFormField(
          hint: l10n.contactHint,
          controller: _contact,
          focusNode: _focus.nodeFor('contact'),
          isOnSheet: false,
          maxLength: maxProfileContact,
          formatters: [LengthLimitingTextInputFormatter(maxProfileContact)],
        ),
        if (widget.checks case final checks?)
          _folded(
            Padding(
              padding: const EdgeInsets.only(top: NumerSpace.lg),
              child: checks,
            ),
          ),
      ],
    },
  );

  Widget _folded(Widget child) =>
      NumerFocusFold(hidden: _focus.hidesChrome, child: child);

  Widget _action(AppLocalizations l10n) {
    if (_step < _steps - 1) {
      return Center(
        child: IconButton(
          tooltip: l10n.tourNext,
          iconSize: 32,
          color: Theme.of(context).colorScheme.primary,
          onPressed: _hasName(l10n) ? () => _goTo(_step + 1) : null,
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: widget.canFinish && !_isSaving ? _finish : null,
        child: NumerButtonChild(
          label: l10n.completeSetupButton,
          loading: _isSaving,
          loadingHint: l10n.loadingHint,
        ),
      ),
    );
  }
}
