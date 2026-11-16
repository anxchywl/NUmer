import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'community_rules_screen.dart';

Future<bool> confirmCommunityRules(
  BuildContext context,
  SharedPreferences prefs,
  String uid,
) async {
  final key = 'muto_rules_accepted_v1_$uid';
  if (prefs.getBool(key) == true) return true;

  final accepted = await Navigator.of(
    context,
    rootNavigator: true,
  ).push<bool>(_CommunityRulesRoute());
  if (accepted != true || !context.mounted) return false;

  return prefs.setBool(key, true);
}

class _CommunityRulesRoute extends MaterialPageRoute<bool> {
  _CommunityRulesRoute()
    : super(builder: (_) => const CommunityRulesScreen(askToAccept: true));

  @override
  bool get currentResult => false;
}
