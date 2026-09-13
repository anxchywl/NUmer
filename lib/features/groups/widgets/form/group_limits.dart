import 'package:flutter/services.dart';

const maxGroupNameLength = 32;
const maxGroupDescriptionLength = 64;

final groupNameFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp(r'[\p{L}\p{N} ]', unicode: true)),
  LengthLimitingTextInputFormatter(maxGroupNameLength),
];

final groupDescriptionFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp(r'[\p{L}\p{N}\s]', unicode: true)),
  LengthLimitingTextInputFormatter(maxGroupDescriptionLength),
];
