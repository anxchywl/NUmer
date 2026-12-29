import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/identity/module_session.dart';
import 'package:numer_app/core/modules/module_camera.dart';
import 'package:numer_app/core/modules/module_shots.dart';
import 'package:numer_ui/numer_ui.dart';
import 'package:provider/provider.dart';

class _Shots extends ModuleShots {
  _Shots() : super(root: () async => Directory.systemTemp);

  final kept = <String>[];

  @override
  Future<void> put(String uid, String id, String look, Uint8List png) async =>
      kept.add('$uid/$id');
}

void main() {
  late _Shots shots;
  String? uid;

  setUp(() {
    shots = _Shots();
    uid = 'u1';
  });

  Future<void> pump(
    WidgetTester tester,
    Widget content, {
    double opacity = 1,
  }) => tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ModuleShots>.value(value: shots),
        Provider<ModuleSession>(
          create: (_) => ModuleSession(
            idToken: ({bool forceRefresh = false}) async => 'token',
            currentUid: () => uid,
            signOut: () async {},
          ),
        ),
      ],
      child: MaterialApp(
        home: ModuleCamera(
          id: 'events',
          child: NumerScrollPage(
            title: const Text('Events'),
            slivers: [
              SliverFadeTransition(
                opacity: AlwaysStoppedAnimation(opacity),
                sliver: SliverToBoxAdapter(child: content),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Future<void> settle(WidgetTester tester) => tester.runAsync(() async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 1500));
      await Future<void>.delayed(const Duration(milliseconds: 60));
      await tester.pump();
    }
  });

  testWidgets('a settled page is remembered', (tester) async {
    await pump(tester, const SizedBox(height: 300));
    await settle(tester);
    expect(shots.kept, ['u1/events']);
  });

  testWidgets('a loading page is not', (tester) async {
    await pump(tester, const NumerPending(child: SizedBox(height: 300)));
    await settle(tester);
    expect(shots.kept, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a page whose content is still fading in is not', (tester) async {
    await pump(tester, const SizedBox(height: 300), opacity: 0.4);
    await settle(tester);
    expect(shots.kept, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('nothing is kept once another account is in', (tester) async {
    await pump(tester, const SizedBox(height: 300));
    uid = 'u2';
    await settle(tester);
    expect(shots.kept, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });
}
