import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/modules/module_camera.dart';
import 'package:numer_app/core/modules/module_descriptor.dart';
import 'package:numer_app/core/modules/module_look.dart';
import 'package:numer_app/core/modules/module_shots.dart';
import 'package:numer_app/l10n/app_localizations.dart';

import 'campus_look.dart';

const campusPanelHeight = 146.0;

const _maxTextScale = 1.15;
const _tilt = -9 * math.pi / 180;

// the screen starts a little before the middle and runs out of the panel
const _screenStart = 0.47;
const _screenWidth = 0.64;
const _screenTop = 38.0;

// the others also have colours of their own that keep their meaning
const _oneColour = {'events', 'clavis'};

const _soonWash = 0.55;

// a module as its name and a look at its screen
class CampusPanel extends StatelessWidget {
  const CampusPanel({super.key, required this.module, this.onOpen});

  final ModuleDescriptor module;

  // null while it is only announced
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = module.title(l10n);
    final panel = _panel(context, title, isSoon: onOpen == null);
    if (onOpen == null) {
      return Semantics(
        container: true,
        label: '$title, ${l10n.campusSoon}',
        excludeSemantics: true,
        child: panel,
      );
    }
    return NumerPressable(
      style: NumerPressStyle.tile,
      semanticLabel: title,
      onTap: onOpen,
      child: panel,
    );
  }

  Widget _panel(BuildContext context, String title, {required bool isSoon}) =>
      _PanelGround(
        isFaint: isSoon,
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            clipBehavior: Clip.none,
            children: [
              PositionedDirectional(
                start: NumerSpace.xl,
                width: box.maxWidth * _screenStart - NumerSpace.xxl,
                top: 0,
                bottom: 0,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: _maxTextScale,
                    child: _name(context, title, isSoon: isSoon),
                  ),
                ),
              ),
              Positioned(
                left: box.maxWidth * _screenStart,
                top: _screenTop,
                width: box.maxWidth * _screenWidth,
                child: Transform.rotate(
                  angle: _tilt,
                  alignment: Alignment.topLeft,
                  child: _Screen(module: module, isFaint: isSoon),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _name(BuildContext context, String title, {required bool isSoon}) {
    if (!isSoon) return Text(title, style: context.text.heading);
    final color = context.text.meta.color;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: NumerSpace.xs,
      children: [
        Text(title, style: context.text.heading.copyWith(color: color)),
        Text(
          AppLocalizations.of(context)!.campusSoon,
          style: context.text.meta,
        ),
      ],
    );
  }
}

// keeps the place of what comes next
class CampusSoonPanel extends StatelessWidget {
  const CampusSoonPanel({super.key});

  @override
  Widget build(BuildContext context) => _PanelGround(
    isFaint: true,
    child: Center(
      child: Text(
        AppLocalizations.of(context)!.campusSoon,
        style: context.text.itemStrong.copyWith(color: context.text.meta.color),
      ),
    ),
  );
}

class _PanelGround extends StatelessWidget {
  const _PanelGround({required this.child, this.isFaint = false});

  final Widget child;
  final bool isFaint;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerLow;
    return ClipRRect(
      borderRadius: BorderRadius.circular(NumerRadius.field),
      child: ColoredBox(
        color: isFaint ? color.withValues(alpha: 0.6) : color,
        child: SizedBox(
          height: campusPanelHeight,
          width: double.infinity,
          child: child,
        ),
      ),
    );
  }
}

class _Screen extends StatelessWidget {
  const _Screen({required this.module, required this.isFaint});

  final ModuleDescriptor module;
  final bool isFaint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const rounding = BorderRadius.vertical(
      top: Radius.circular(NumerRadius.tile),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: rounding,
        boxShadow: NumerShadow.lift(scheme.shadow, 0.4),
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: rounding,
          border: Border.all(color: scheme.outlineVariant),
          color: isFaint
              ? scheme.surfaceContainerLow.withValues(alpha: _soonWash)
              : null,
        ),
        child: ClipRRect(
          borderRadius: rounding,
          child: _Face(module: module),
        ),
      ),
    );
  }
}

// the last look at the module, or its stand-in before the first one
class _Face extends StatelessWidget {
  const _Face({required this.module});

  final ModuleDescriptor module;

  @override
  Widget build(BuildContext context) {
    final shot = _shot(context);
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: AspectRatio(
        aspectRatio: 1 / moduleShotAspect,
        child: AnimatedSwitcher(
          duration: NumerMotion.of(context, NumerMotion.slow),
          child: shot == null
              ? _before(context)
              : Image.memory(
                  shot,
                  key: ValueKey(shot),
                  fit: BoxFit.fitWidth,
                  alignment: Alignment.topCenter,
                  filterQuality: FilterQuality.medium,
                  gaplessPlayback: true,
                  excludeFromSemantics: true,
                ),
        ),
      ),
    );
  }

  Uint8List? _shot(BuildContext context) {
    final shots = context.watch<ModuleShots?>();
    if (shots == null) return null;
    final uid = context.read<ModuleSession>().currentUid;
    return uid == null ? null : shots.of(uid, module.id, moduleLookOf(context));
  }

  Widget _before(BuildContext context) {
    final preview = module.preview;
    if (preview == null) return _sample(context);
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.topCenter,
        maxHeight: double.infinity,
        child: MediaQuery.withNoTextScaling(child: preview(context)),
      ),
    );
  }

  Widget _sample(BuildContext context) {
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final image = Image.asset(
      'assets/campus/${module.id}_${theme.brightness.name}_$language.webp',
      fit: BoxFit.fitWidth,
      alignment: Alignment.topCenter,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => const SizedBox.expand(),
    );
    if (!_oneColour.contains(module.id)) return image;
    return ColorFiltered(
      colorFilter: campusLookTint(theme.colorScheme.primary),
      child: image,
    );
  }
}
