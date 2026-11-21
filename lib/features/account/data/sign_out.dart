import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:numer_app/app/app_state.dart';
import 'package:numer_app/core/upcoming/upcoming_store.dart';
import 'package:numer_app/features/auth/auth.dart';

Future<void> signOutAndReset(BuildContext context) async {
  final appState = context.read<AppState>();
  final auth = context.read<AuthController>();
  final upcoming = context.read<UpcomingStore>();
  final uid = auth.currentUser?.uid;
  await appState.stopAndSaveAllActiveSessions();
  await appState.waitForPendingReflections();
  // stopping sync pushes once within its own 5 s budget and reports a timeout once
  await auth.signOut();
  appState.reset();
  // cleared last, a module callback that was still running cannot write it back
  if (uid != null) await upcoming.clear(uid);
}
