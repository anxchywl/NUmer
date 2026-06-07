import 'package:flutter/services.dart';

// the rules accept 8 to 64 letters and digits
const maxJoinCodeLength = 64;

bool isJoinCodeLongEnough(String code) => code.trim().length >= 8;

final joinCodeInputFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
  LengthLimitingTextInputFormatter(maxJoinCodeLength),
];
