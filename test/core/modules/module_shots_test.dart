import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:numer_app/core/modules/module_shots.dart';

void main() {
  final png = Uint8List.fromList([1, 2, 3]);
  late Directory root;

  ModuleShots open() => ModuleShots(root: () async => root);

  setUp(() => root = Directory.systemTemp.createTempSync('shots'));
  tearDown(() => root.deleteSync(recursive: true));

  Future<Uint8List?> read(ModuleShots shots, String uid, String look) async {
    shots.of(uid, 'events', look);
    // what is asked for next waits until the reading is done
    await shots.clear('nobody');
    return shots.of(uid, 'events', look);
  }

  test('a picture is there after a restart, only in its look', () async {
    await open().put('u1', 'events', 'light', png);

    expect(await read(open(), 'u1', 'light'), png);
    expect(await read(open(), 'u1', 'dark'), isNull);
    expect(await read(open(), 'u2', 'light'), isNull);
  });

  test('clearing takes one account and what is still being written', () async {
    final shots = open();
    await shots.put('u2', 'events', 'light', png);
    final writing = shots.put('u1', 'events', 'light', png);
    await shots.clear('u1');
    await writing;

    expect(await read(open(), 'u1', 'light'), isNull);
    expect(await read(open(), 'u2', 'light'), png);
  });

  test('a disk that refuses leaves the drawing', () async {
    final shots = ModuleShots(
      root: () async => throw const FileSystemException('full'),
    );
    await shots.put('u1', 'events', 'light', png);
    expect(await read(shots, 'u1', 'dark'), isNull);
    await shots.clear('u1');
  });
}
