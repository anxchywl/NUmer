import 'package:flutter/widgets.dart';

import 'numer_sheet.dart';
import 'numer_sheet_question.dart';

// an open sheet turns into the question, anywhere else it is a sheet of its own
Future<bool> showNumerConfirm(
  BuildContext context, {
  required String title,
  String? body,
  required String confirmLabel,
  bool destructive = false,
  // the sheet it is asked in closes after a yes
  bool closesSheet = false,
}) async {
  final host = NumerSheetQuestionHost.of(context);
  if (host != null) {
    return host.ask(
      title: title,
      body: body,
      confirmLabel: confirmLabel,
      isDestructive: destructive,
      closesSheet: closesSheet,
    );
  }
  final answer = await showNumerFormSheet<bool>(
    context,
    builder: (context) => NumerQuestion(
      title: title,
      body: body,
      confirmLabel: confirmLabel,
      isDestructive: destructive,
      onAnswer: Navigator.of(context).pop,
    ),
  );
  return answer ?? false;
}
