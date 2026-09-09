import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:numer_ui/numer_ui.dart';

import '../models/profile_avatar.dart';
import '../monster/monster_avatar.dart';
import '../monster/monster_index.dart';

// an image, a character, an icon from before the characters, or the initials
class UniversalAvatar extends StatelessWidget {
  final String? name;
  final int? avatarIndex;
  final int? avatarColorValue;
  final String? avatarImageBase64;
  final Uint8List? avatarImageBytes;
  final double size;
  final double? fontSize;

  // a character moves, only for the few large ones on a screen
  final bool isLive;

  const UniversalAvatar({
    super.key,
    this.name,
    this.avatarIndex,
    this.avatarColorValue,
    this.avatarImageBase64,
    this.avatarImageBytes,
    required this.size,
    this.fontSize,
    this.isLive = false,
  });

  @override
  Widget build(BuildContext context) {
    final bytes = avatarImageBytes;
    if (bytes != null && bytes.isNotEmpty) {
      return _wrapImage(Image.memory(bytes, fit: BoxFit.cover));
    }

    final image = avatarImageBase64;
    if (image != null && image.isNotEmpty) {
      try {
        return _wrapImage(Image.memory(base64Decode(image), fit: BoxFit.cover));
      } on FormatException {
        return _buildFallback(context);
      }
    }

    return _buildFallback(context);
  }

  Widget _buildFallback(BuildContext context) {
    final monster = monsterNumberOf(avatarIndex);
    if (monster != null) {
      return MonsterView(number: monster, size: size, isLive: isLive);
    }

    // preset icon option
    final option = profileAvatarOptionFor(avatarIndex);
    if (option != null) {
      final colorValue = avatarColorValue;
      final Color bgColor = colorValue != null
          ? Color(colorValue)
          : option.background;
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
        child: Icon(
          option.icon,
          size: size * 0.6,
          color: avatarColorValue != null
              ? (ThemeData.estimateBrightnessForColor(bgColor) ==
                        Brightness.dark
                    ? Colors.white
                    : Colors.black87)
              : profileAvatarForeground(option),
        ),
      );
    }

    return _buildInitials(context);
  }

  Widget _buildInitials(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initials = avatarInitials(name);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: initials.isEmpty
          ? Icon(
              Icons.person,
              size: size * 0.6,
              color: scheme.onPrimaryContainer,
            )
          : ExcludeSemantics(
              child: Text(
                initials,
                maxLines: 1,
                textScaler: TextScaler.noScaling,
                style: context.text
                    .initials(fontSize ?? size * 0.375)
                    .copyWith(color: scheme.onPrimaryContainer),
              ),
            ),
    );
  }

  Widget _wrapImage(Widget image) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(child: image),
    );
  }
}

String avatarInitials(String? name) {
  final words = (name ?? '').split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return words.take(2).map((w) => w.characters.first.toUpperCase()).join();
}
