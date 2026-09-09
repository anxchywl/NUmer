import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:numer_app/features/account/account.dart';

import '../../models/group_statistics.dart';

// keeps the decoded picture, so an update does not make it blink
class MemberAvatar extends StatefulWidget {
  const MemberAvatar({
    super.key,
    required this.member,
    required this.size,
    this.isLive = false,
  });

  final MemberStudyData member;
  final double size;
  final bool isLive;

  @override
  State<MemberAvatar> createState() => _MemberAvatarState();
}

class _MemberAvatarState extends State<MemberAvatar> {
  late Uint8List? _picture = _decode();

  @override
  void didUpdateWidget(MemberAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.member.avatarBase64 != widget.member.avatarBase64) {
      _picture = _decode();
    }
  }

  Uint8List? _decode() {
    final encoded = widget.member.avatarBase64;
    if (encoded == null || encoded.isEmpty) return null;
    try {
      return base64Decode(encoded);
    } on FormatException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) => UniversalAvatar(
    name: widget.member.name,
    avatarIndex: widget.member.avatarIndex,
    avatarColorValue: widget.member.avatarColorValue,
    avatarImageBytes: _picture,
    size: widget.size,
    isLive: widget.isLive,
  );
}
