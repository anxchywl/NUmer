import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/data/storage/storage.dart';
import 'package:numer_app/core/data/sync/sync_service.dart';

import 'recording_firestore.dart';

class _Offline implements Connectivity {
  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => [
    ConnectivityResult.none,
  ];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      const Stream.empty();
}

class _ReadOrder extends RecordingFirestore {
  final reads = <String>[];

  late final _ordered = _Pages(reads);

  @override
  Map<String, List<QueryDocumentSnapshot<Map<String, dynamic>>>> get pages =>
      _ordered;
}

// a page is taken out once, when its collection is read
class _Pages
    implements Map<String, List<QueryDocumentSnapshot<Map<String, dynamic>>>> {
  _Pages(this.reads);

  final List<String> reads;

  @override
  List<QueryDocumentSnapshot<Map<String, dynamic>>>? remove(Object? key) {
    reads.add('$key'.split('/').last);
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('grades are pulled after the courses and semesters they name', () async {
    final directory = await Directory.systemTemp.createTemp('pull_order');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => directory.path,
        );
    addTearDown(() async {
      await Storage.closeForSignOut();
      await directory.delete(recursive: true);
    });
    await Storage.configureForUser('order');
    final firestore = _ReadOrder();
    final service = SyncService(
      firestore: firestore,
      connectivity: _Offline(),
      isSignedIn: () => true,
    );
    await service.start(uid: 'order', deviceId: 'device');
    addTearDown(service.stop);

    await service.pullSince(full: true);

    final grades = firestore.reads.indexOf('courseGrades');
    expect(firestore.reads.indexOf('courses'), inInclusiveRange(0, grades));
    expect(firestore.reads.indexOf('semesters'), inInclusiveRange(0, grades));
  });
}
